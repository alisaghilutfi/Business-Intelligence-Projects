# retail-profitability — state

- Status: In progress. PR #17 merged to main (2026-11-16).
- Phase: Theme + conditional formatting applied and merged (PR #17).
- Model state: Complete. 23 measures in Sales/Profit/Volume folders. All columns hidden.
- Report state: 4 pages built (Overview, Sales Analysis, Profitability, Customers). Theme applied. P3 negative-margin conditional formatting on SubCategory and State charts.

## Blockers
None.

## Next step
P4 sidebar nav deferred to polish pass.
- YoY and LY figures are wrong until one year is selected: with no selection they compare
  2018-2021 with roughly 2018-2020. Year slicers have no default and are not synced across pages.
- Add alt text to 41 visuals and explicit titles to 13 charts and tables.
- p2_kpi_top_cat shows only Total Sales, not the top category.
- p3_rail_discount: replace the donut of average discount with a bar chart.
- Page 2, top right: the planned category status badges were never built.
