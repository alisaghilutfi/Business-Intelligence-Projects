# E-Commerce Performance & Cost Optimisation — Shipping break-even and cross-sell signals for Whiskique

An end-to-end Power BI report on the Whiskique pet supply dataset (24,404 order lines)
answering two levers that together determine net profitability: where shipping costs can
be reduced without hurting revenue, and which product combinations most reliably drive
cross-sell and upsell conversions.

![Dashboard](docs/images/dashboard_01_Executive_Summary.PNG)

---

## The Problem

Whiskique's operations team needs to know where shipping costs can be reduced without
hurting revenue. Its marketing team needs to know which product combinations most
reliably drive cross-sell conversions. Both questions share the same transactional data
but require different analytical structures — a shipping cost model and a market basket
view.

**Shipping at 25% of revenue.** At $385K on $1.55M revenue, shipping is the primary
cost lever. Identifying the quantity break-even point where consolidation saves money
requires dynamic recalculation across a volume range — not a static table.

**No joined market basket view.** Product pair affinity cannot be calculated from
`fact_Sales` alone without a self-join structure that standard star schemas do not
support natively. A calculated duplicate fact table with M:M cross-filter is required.

---

## Architecture

```mermaid
flowchart LR
    A([Whiskique\n24,404 order lines\nDec 2020-Dec 2021]) -->|Import| B[Snowflake schema\nfact_Sales · dim_Product\ndim_Customer · dim_Date\nfact_Market_Baskets]
    B -->|Import| C[Ecommerce_Analysis.SemanticModel\nWhat-if parameter · 12 DAX measures]
    C -->|live connection| D[Ecommerce_Analysis.Report\n7-page report]

    style A fill:#E1F5EE,stroke:#0F6E56,color:#085041
    style B fill:#EEEDFE,stroke:#534AB7,color:#26215C
    style C fill:#E6F1FB,stroke:#185FA5,color:#0C447C
    style D fill:#E6F1FB,stroke:#185FA5,color:#0C447C
```

---

## Key Technical Decisions

- **What-if parameter (Blended Shipping Cost Factor)** — all shipping measures
  recalculate dynamically; cost curves plotted across the full volume range make
  the break-even point visible without manual calculation or rebuilding visuals.

- **`fact_Market_Baskets` as a calculated duplicate of `fact_Sales` with M:M
  BothDirections on Invoice No** — enables product pair correlation without
  self-joins; the intentional M:M relationship is documented in `CLAUDE.md` to
  prevent future "cleanup" from removing it.

- **`dim_State_Mapping` M:M BothDirections on Order State** — intentional to allow
  region filtering to flow bidirectionally across the model.

- **Decision progression across the main pages** — Executive Summary (P&L overview) →
  Shipping Metrics (cost optimisation) → Market Basket Analysis (cross-sell candidates).
  Mirrors the actual workflow: understand the business first, then drill into the
  two optimisation levers. Four supporting pages (Product Info, Customer Info,
  Quantity Info, Data Clean Up) hold the detail views and a data check.

---

## What Was Built

| Artifact | Type | Description |
|---|---|---|
| `Ecommerce_Analysis.Report` | Report | 7-page Power BI report — Data Clean Up, Customer Info, Product Info, Quantity Info, Executive Summary, Shipping Metrics, Market Basket Analysis |
| `Ecommerce_Analysis.SemanticModel` | Semantic model | Import · snowflake schema · `_Measures` table (12 measures) · What-if parameter · `fact_Market_Baskets` M:M |

---

## Semantic Model — DAX Measure Library

| Display folder | Measures |
|---|---|
| Profitability | Profit % |
| Shipping | Shipping (Baseline), Shipping (What-if), Shipping (Difference), and the Baseline, What-if and Difference running totals — cost optimisation |
| Customers | Number of Customers, Customer LTV (avg) — Total Sales / Number of Customers |
| What-if | What-if quantity Value, Blended Shipping Cost Factor |
| Diagnostics | Total_Rows — row-count check |

Total Sales and Profit (Baseline) are not measures: the visuals aggregate the `Sales` column and the `Profit (Baseline)` calculated column directly.

---

## Report Pages

**Executive Summary**
KPI cards (Sales, Profit (Baseline), Profit %, Shipping (Baseline)), sales by
category and product, a profit % treemap, a state map of sales, and a product slicer.

**Shipping Metrics**
What-if quantity slicer (drives Blended Shipping Cost Factor), cards for Shipping
(Baseline), (What-if) and (Difference), cumulative running totals over time, shipping by
product, and a state and region map. Identifies break-even volume and high-cost states.

**Market Basket Analysis**
Product-level table, sales and profit % by product, and a product bar chart.
Intended as the starting point for "frequently bought together" prompts.

**Product Info, Customer Info, Quantity Info**
Detail pages: sales, quantity and shipping cost per 1,000 miles by product; Customer LTV
by state and customers by region; quantity and sales by order and invoice.

**Data Clean Up**
Data check: Total_Rows, an Invoice No count and a customer-by-state table.

---

## Key Findings

- **Total revenue $1.55M, profit margin 27.50% ($427K)**; shipping at $385K = 25%
  of revenue — the primary cost lever.
- **Quantity-based consolidation lowers shipping** — Shipping (What-if) is $473,792.50
  at quantity 1, about 12.5% lower at quantity 2 (factor 0.8) and $326,054.50 at
  quantity 5 (about 31% lower); each further tier cuts less than the first two.
- **The Market Basket Analysis page shows sales and profit % by product** in a table,
  a combo chart and a bar chart — the input for choosing "frequently bought together"
  candidates. It does not calculate product-pair correlation.
- **Certain states show disproportionately high shipping costs relative to revenue** —
  possible carrier or fulfilment centre inefficiencies worth investigating.

**Analyst blind spots acknowledged:** Whiskique is a fictitious dataset — patterns
are illustrative. LTV is a simple average (does not account for purchase frequency or
tenure). Shipping model assumes uniform discount structure, not real carrier tiers.
Correlation ≠ causation: cross-sell affinity requires an A/B test to confirm
incremental revenue effect.

---

## How to Explore This Project

- **Report:** `Ecommerce_Analysis.Report/definition/pages/` — PBIR visual JSON per page
- **Semantic model:** `Ecommerce_Analysis.SemanticModel/definition/tables/_Measures.tmdl` — all DAX measures and the What-if parameter
- **`CLAUDE.md`** — project goal, KPIs, grain, data sources, stakeholders, constraints, M:M relationship rationale
- **`decisions.md`** — dated log of design decisions with rationale
- **`state.md`** — current status, blockers, and next actions

---

## Data

| Field | Detail |
|---|---|
| Source | Whiskique fictitious pet supply dataset |
| Grain | One row per line item sold (Stock Code × Invoice No × Transaction Date) |
| Rows | 24,404 order lines (25,065 rows in the source file; 661 without an Invoice No removed) |
| Date range | Dec 2020 – Dec 2021 |
| Known gaps | LTV does not account for frequency or tenure; shipping model is uniform, not carrier-tiered |

---

*Built by [Ali Saghi](https://www.linkedin.com/in/ali-saghi-fabric/) · [Lotusoftware](https://lotusoftware.hashnode.dev) · October 2026*
