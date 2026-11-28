# Retail Finance KPI Dashboard | Power BI

**Gross margin held, but refunds reduced profitability in 2023.**

I worked as Data Lead on this two-day team project during the iO-Sphere Level 4 Data Analytics Skills Bootcamp (26–27 November 2026). We analysed sales and returns for Prism, a simulated fashion retailer, and built a dashboard to help the CFO understand changes in profitability.

**Tools:** Power BI, Power Query, DAX, SQL and Google BigQuery  
**Reporting period:** January-December 2023, compared with 2022

![2023 finance dashboard showing four KPIs, monthly margin after refunds and return rates by product category.](dashboard-2023.png)

## Business question

> Are we making money on what we sell, after returns and coupons?

We wanted to understand how much revenue remained after product costs and refunds, how this had changed since 2022 and where Prism should investigate further.

The dataset we used did not include the actual monetary value of coupon discounts, so we tracked coupon usage separately rather than deducting it from profit.

## My contributions

As the team's Data Lead, I:

- Built a one-page interactive Power BI dashboard with four KPI cards, a monthly trend, a product-category breakdown and a year slicer.
- Designed the finance metric tree, breaking down margin after refunds into gross margin and the refund-to-revenue ratio, with return rate and coupon usage as supporting KPIs.
- Used shared date and product dimensions to analyse sales and returns without directly joining the two fact tables.
- Created DAX measures for profitability, return rates, coupon usage and year-on-year comparisons, as well as a dynamic headline and conditional formatting.
- Prepared SQL queries in BigQuery to check the four KPIs, aggregating sales and returns separately before joining the annual totals to avoid double counting.
- Presented the main financial findings and the increase in coupon usage to the simulated CFO, explaining what the numbers told us and what we could not conclude from the available data.

We worked together to select and define the KPIs and agree on a recommendation.

## Data and reporting model

The original CSV snapshot contained 443,018 sales item lines (357,530 distinct orders), 117,966 return records and 61,161 products. The analysis covered 2022 and 2023.

| Table | Grain | Key fields used |
| --- | --- | --- |
| `fact_sales` | Sales item line | `transaction_id`, `date`, `item_id`, `item_quantity`, `line_revenue`, `line_margin`, `transaction_coupon` |
| `fact_returns` | Return record | `return_date`, `item_id`, `return_quantity`, `return_status`, `refund_value` |
| `dim_date` | One calendar date | `date`, `year`, `month_name`, `month_num` |
| `dim_product` | One product | `item_id`, `item_main_category` |

![Finance reporting model showing the relationships between sales, returns and their shared dimensions.](data-model.png)

Sales and returns are recorded at different levels of detail and use different dates: the order date and the return date. The shared date and product dimensions allow both fact tables to be filtered by the same reporting period and product category, without joining sales directly to returns and risking inflated totals.

## KPI definitions

| KPI | Calculation | What it tells us |
| --- | --- | --- |
| Margin after refunds | (Gross profit − refund value) / original line revenue | The proportion of revenue remaining after product costs and refunds, before coupon discounts |
| Gross margin | Gross profit / original line revenue | Product profitability before refunds and coupon discounts |
| Return rate | Units returned / units sold | The proportion of units returned relative to units sold in the same period, including exchanges |
| Coupon usage rate | Distinct orders with a coupon / all distinct orders | How often customers use coupons, not how much the discounts cost |

Guest orders are included. Exchanges have zero refund value in the original dataset, so they contribute to the return rate but not to the monetary refund total. Orders with multiple sales lines are counted only once when calculating coupon usage.

### Metric tree

![2023 metric tree showing the relationship between margin after refunds, gross margin, refund-to-revenue ratio and supporting KPIs.](metric-tree.png)

I created this metric tree to show how the financial KPIs relate to each other and identify the factors affecting profitability. Gross margin minus the refund-to-revenue ratio gives margin after refunds. Return rate helps explain refund pressure, while coupon usage is tracked separately.

## Findings

| KPI | 2022 | 2023 | Year-on-year change |
| --- | ---: | ---: | ---: |
| Margin after refunds | 27.56% | 26.88% | −0.68 pp |
| Gross margin | 45.95% | 45.78% | −0.17 pp |
| Return rate | 25.70% | 27.54% | +1.84 pp |
| Coupon usage rate | 1.50% | 3.57% | +2.06 pp |

*pp = percentage points. Changes are calculated using unrounded values.*

- **Returns put pressure on profitability.** Gross margin stayed fairly stable, but refunds increased from £790,675 to £843,154 and accounted for a larger share of revenue.
- **July was a particularly weak month.** Margin after refunds reached its 2023 low of 11.22% in July before recovering to 29.62% in December. The analysis does not establish what caused the July decline.
- **Return rates varied by category.** Shoes & Bags had the highest return rate in 2023 (34.8%), followed by Suits & Tops (27.6%). These categories provide a starting point for investigating the causes of returns.
- **Coupon usage more than doubled.** This is not necessarily a negative result: coupons may encourage additional purchases, but usage alone does not tell us whether they improve profitability.

## Recommendation

We recommended that the Director of E-commerce investigate why returns are so high, starting with Shoes & Bags, and aim to reduce the overall return rate to below 26% in 2024.

We also recommended monitoring repeat purchase rate and revenue to ensure that changes intended to reduce returns do not come at the expense of the customer experience or sales.

To understand profitability more fully, the next step would be to analyse actual coupon discounts, order history and the costs recovered from returned stock.

## Dashboard functionality

The report allows users to select 2022, 2023 or both years. The headline, KPI values and charts respond to the selected period.

For 2023, the KPI cards show changes against 2022 using arrows and text as well as colour. Blue indicates a favourable change, orange an unfavourable change and grey a neutral comparison. Coupon usage is neutral because higher usage is not necessarily good or bad.

### Two-year overview

![Combined dashboard for 2022 and 2023 showing overall KPI values, monthly margins by year and return rates by product category.](dashboard-2022-2023.png)

## KPI validation

I prepared SQL checks for the four KPIs as part of the project. The queries in [`kpi-validation.sql`](kpi-validation.sql) are based on those checks and aggregate the sales and returns tables separately before joining their annual totals.

The [`kpi-measures.dax`](kpi-measures.dax) file documents the measure logic. It is a reconstructed reference rather than a direct export of the Power BI model.

## Limitations

- Revenue excludes shipping and is measured before coupon discounts and refunds. Margin after refunds excludes monetary coupon discounts and assumes no recovery of returned product costs.
- Margin after refunds is not net profit. It excludes operating expenses and uses original revenue rather than revenue after refunds as its denominator.
- The return rate compares units returned during a period with units sold during that period. Some returns may relate to purchases made earlier, so it is not a sales-cohort return rate.

## Repository contents

| File                      | Description                                                   |
| ------------------------- | ------------------------------------------------------------- |
| `dashboard-2023.png`      | Dashboard with 2023 selected and comparisons with 2022        |
| `dashboard-2022-2023.png` | Dashboard with both years selected                            |
| `data-model.png`          | Finance data model                                            |
| `metric-tree.png`         | 2023 metric tree                                              |
| `kpi-measures.dax`        | DAX measure reference                                         |
| `kpi-validation.sql`      | BigQuery SQL queries for checking annual KPIs                 |

The original training data, team pack and Power BI file are not included. Rebuilding the report or running the queries requires authorised access to the training dataset.

This was a simulated educational project. The recommendations were not implemented in a live business.

**Acknowledgement:** iO-Sphere provided the scenario and training data. The project was completed collaboratively as part of the Data Analytics Skills Bootcamp.
