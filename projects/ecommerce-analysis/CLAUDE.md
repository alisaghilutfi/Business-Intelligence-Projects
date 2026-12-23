# E-Commerce Performance & Cost Optimisation

## Goal

Identify where shipping costs can be reduced without hurting revenue, and which product combinations most reliably drive cross-sell and upsell conversions, to improve net profitability for Whiskique.

## Metrics / KPIs

- Total Sales ($1.55M baseline)
- Profit Margin % (27.50% baseline)
- Shipping (Baseline) — tiered shipping cost model
- Shipping (What-if) — dynamic cost under blended shipping cost factor parameter
- Shipping (Difference) — cost reduction from consolidation
- Profit (Baseline)
- Customer LTV (`Total Sales / Number of Customers`)
- Sales and profit % by product (Market Basket Analysis page) — input for cross-sell candidates

## Grain

One row per line item sold (`fact_Sales`). Grain: Stock Code × Invoice No × Transaction Date.

## Data sources

- `fact_Sales` — 24,404 rows (the source file has 25,065; 661 rows without an Invoice No are removed in Power Query): product, quantity, sales, COGS, shipping cost, customer, invoice (Dec 2020–Dec 2021)
- `dim_Product` — Stock code, description, category, weight, landed cost, shipping cost per 1K miles
- `dim_Customer` — Customer ID, order city, state, postal code, lat/lon
- `dim_State_Mapping` — State-to-region lookup; M:M with dim_Customer on Order State (intentional BothDirections)
- `fact_Invoice_Totals` — Invoice-level totals (Invoice No, total quantity, total sales)
- `fact_Market_Baskets` — Calculated duplicate of fact_Sales for basket analysis; M:M with fact_Sales on Invoice No (intentional BothDirections)
- `dim_Date` — Generated date dimension (2020-01-01 to 2021-12-31); marked as official date table

## Stakeholders

Operations team (shipping optimisation) and marketing team (cross-sell/upsell).

## Constraints

- Fictitious dataset (Whiskique pet supply) — findings are illustrative, not empirically validated
- LTV is a simple average; does not account for purchase frequency or tenure
- Shipping model assumes uniform discount structure (not real carrier tiers)
- Correlation ≠ causation: cross-sell affinity requires A/B test to confirm incremental revenue effect

## Notes from original README

**Problem statement:** Whiskique's operations team needs to know where shipping costs can be reduced without hurting revenue; its marketing team needs to know which product combinations most reliably drive cross-sell and upsell conversions — two levers that together determine net profitability.

**Architecture:** Snowflake schema. `fact_Sales` as central fact joined to `dim_Product`, `dim_Customer`, `dim_State_Mapping`, `fact_Invoice_Totals`, and `fact_Market_Baskets`. 24,404 rows, Dec 2020–Dec 2021.

**Key design decisions:**
- What-if parameter (Blended Shipping Cost Factor) on Shipping Metrics page — allows dynamic recalculation of all shipping measures without rebuilding visuals; finds the quantity break-even where consolidation saves money.
- `fact_Market_Baskets` as a calculated duplicate of `fact_Sales` with M:M BothDirections on Invoice No — enables product pair correlation without self-joins; intentional design documented in CLAUDE.md.
- `dim_State_Mapping` M:M BothDirections on Order State — intentional to allow region filtering to flow bidirectionally.
- Seven-page report. Main pages: Executive Summary (P&L overview), Shipping Metrics (cost optimisation), Market Basket Analysis (cross-sell candidates). Supporting pages: Product Info, Customer Info, Quantity Info, Data Clean Up.

**Key findings:**
- Total revenue $1.55M, profit margin 27.50% ($427K); shipping at $385K = 25% of revenue — primary cost lever.
- Quantity-based consolidation lowers shipping: Shipping (What-if) is $473,792.50 at quantity 1, about 12.5% lower at quantity 2 (factor 0.8) and $326,054.50 at quantity 5 (about 31% lower); each further tier cuts less than the first two.
- The Market Basket Analysis page shows sales and profit % by product (table, combo chart, bar chart) as the input for "frequently bought together" candidates; it does not calculate product-pair correlation.
- Certain states show disproportionately high shipping costs relative to revenue — possible carrier/fulfilment centre inefficiencies.

**Probable next improvements:** Customer cohort analysis page; incorporate actual carrier pricing tiers; A/B test top 5 market basket pairs.
