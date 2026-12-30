# Report standards check: retail-profitability (2026-12-30)

Trial run: report only, nothing blocks. The report was not changed.

## Checker output

Run from the repo root:

```
python .claude/skills/report-standards-tests/scripts/check_report_standards.py projects/retail-profitability/rpt_RetailProfitability.Report projects/retail-profitability/report-standards.yaml
```

Exit code: 1

```
Report: rpt_RetailProfitability.Report     Standards: report-standards.yaml     Result: FAIL (2 of 10 tested rules failed; 1 not checked by this script)

FAIL  text.title_required                Overview / p1_cat_bar (barChart): no title
FAIL  text.title_required                Overview / p1_table (tableEx): no title
FAIL  text.title_required                Overview / p1_trend (lineChart): no title
FAIL  text.title_required                Sales Analysis / p2_rail_shipmode (donutChart): no title
FAIL  text.title_required                Sales Analysis / p2_rail_states (barChart): no title
FAIL  text.title_required                Sales Analysis / p2_table (tableEx): no title
FAIL  text.title_required                Sales Analysis / p2_variance_bars (barChart): no title
FAIL  text.title_required                Profitability / p3_margin_bars (barChart): no title
FAIL  text.title_required                Profitability / p3_rail_discount (donutChart): no title
FAIL  text.title_required                Profitability / p3_rail_states (barChart): no title
FAIL  text.title_required                Profitability / p3_table (tableEx): no title
FAIL  text.title_required                Customers / p4_insight_segment (tableEx): no title
FAIL  text.title_required                Customers / p4_trend_segment (lineChart): no title
FAIL  accessibility.alt_text_required    Overview / p1_cat_bar (barChart): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_kpi_margin (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_kpi_orders (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_kpi_profit (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_kpi_sales (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_slicer_period (slicer): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_slicer_state (slicer): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_table (tableEx): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_title (textbox): no alt text
FAIL  accessibility.alt_text_required    Overview / p1_trend (lineChart): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_kpi_orders (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_kpi_sales (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_kpi_top_cat (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_kpi_yoy (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_rail_shipmode (donutChart): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_rail_states (barChart): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_slicer_category (slicer): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_slicer_period (slicer): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_table (tableEx): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_title (textbox): no alt text
FAIL  accessibility.alt_text_required    Sales Analysis / p2_variance_bars (barChart): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_kpi_discount (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_kpi_margin (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_kpi_profit (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_kpi_yoy (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_margin_bars (barChart): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_rail_alert (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_rail_discount (donutChart): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_rail_states (barChart): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_slicer_category (slicer): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_slicer_period (slicer): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_table (tableEx): no alt text
FAIL  accessibility.alt_text_required    Profitability / p3_title (textbox): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_insight_segment (tableEx): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_kpi_consumer (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_kpi_corporate (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_kpi_homeoffice (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_kpi_margin (cardVisual): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_slicer_period (slicer): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_title (textbox): no alt text
FAIL  accessibility.alt_text_required    Customers / p4_trend_segment (lineChart): no alt text
PASS  page.size                          4 page(s) at 1920x1080
PASS  page.max_visuals                   no page has more than 12 visuals
PASS  text.min_font_size                 no text smaller than 10pt
PASS  accessibility.tab_order_set        every visual has a distinct tab order
PASS  theme.no_visual_level_colours      no literal colour on any visual
PASS  theme.no_visual_level_fonts        no literal font on any visual
PASS  naming.page_names_not_default      no default page names
PASS  naming.visual_names_not_default    no default visual names
Not checked: filters.no_hidden_filters_without_note (this script has no test for it; check by hand or add one)
```

## Hand check: filters.no_hidden_filters_without_note

Result: Checked by hand. No hidden filter found.

Read every JSON file under `rpt_RetailProfitability.Report/definition`:

| Level | Files read | Found |
|---|---|---|
| Report | `report.json` | No `filterConfig` and no filters |
| Page | 4 `page.json` | No `filterConfig` and no filters |
| Visual | 41 `visual.json` | No `filterConfig`, no filters, no `isHiddenInViewMode` |

The report has no `definition/bookmarks` folder, so no bookmark applies a filter.
