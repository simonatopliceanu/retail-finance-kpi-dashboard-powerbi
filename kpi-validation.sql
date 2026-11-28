-- BigQuery Standard SQL
-- Four queries based on the original project to validate annual KPIs.
-- Access to the training dataset is required. These queries were not rerun in BigQuery for this portfolio.
-- Coupon discounts are excluded, in line with the original dashboard methodology.
-- Sales and returns are aggregated separately before joining to prevent double counting.

-- 1. Margin after refunds (%)
WITH sales AS (
    SELECT EXTRACT(YEAR FROM date) AS year,
           SUM(line_revenue) AS revenue,
           SUM(line_margin) AS gross_profit
    FROM `prism-acquire.prism_star.fact_sales`
    GROUP BY year
), refunds AS (
    SELECT EXTRACT(YEAR FROM return_date) AS year,
           SUM(refund_value) AS refund_value
    FROM `prism-acquire.prism_star.fact_returns`
    GROUP BY year
)
SELECT year,
       ROUND(100 * SAFE_DIVIDE(gross_profit - refund_value, revenue), 2)
           AS margin_after_refunds_pct
FROM sales INNER JOIN refunds USING (year)
ORDER BY year;

-- 2. Gross margin (%)
SELECT EXTRACT(YEAR FROM date) AS year,
       ROUND(100 * SAFE_DIVIDE(SUM(line_margin), SUM(line_revenue)), 2)
           AS gross_margin_pct
FROM `prism-acquire.prism_star.fact_sales`
GROUP BY year
ORDER BY year;

-- 3. Return rate (%) — units, including refunds and exchanges
WITH sales AS (
    SELECT EXTRACT(YEAR FROM date) AS year,
           SUM(item_quantity) AS units_sold
    FROM `prism-acquire.prism_star.fact_sales`
    GROUP BY year
), returns AS (
    SELECT EXTRACT(YEAR FROM return_date) AS year,
           SUM(return_quantity) AS units_returned
    FROM `prism-acquire.prism_star.fact_returns`
    GROUP BY year
)
SELECT year,
       ROUND(100 * SAFE_DIVIDE(units_returned, units_sold), 2) AS return_rate_pct
FROM sales INNER JOIN returns USING (year)
ORDER BY year;

-- 4. Coupon usage rate (%) — count orders, not item lines.
-- Portfolio refinement: exclude empty and whitespace-only strings as well as NULL,
-- in line with the KPI definition; the submitted SQL tested only IS NOT NULL.
SELECT EXTRACT(YEAR FROM date) AS year,
       ROUND(100 * SAFE_DIVIDE(
           COUNT(DISTINCT CASE WHEN NULLIF(TRIM(transaction_coupon), '') IS NOT NULL
                               THEN transaction_id END),
           COUNT(DISTINCT transaction_id)
       ), 2) AS coupon_usage_rate_pct
FROM `prism-acquire.prism_star.fact_sales`
GROUP BY year
ORDER BY year;
