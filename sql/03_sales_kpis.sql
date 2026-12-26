-- 1. One row per order (final_sales has one row per product line)
CREATE OR REPLACE TABLE orders AS
SELECT invoice,
       customer_id,
       MIN(invoice_date) AS order_date,
       SUM(quantity)     AS items,
       SUM(revenue)      AS order_value
FROM final_sales
GROUP BY invoice, customer_id;

-- 2. KPIs for each month
CREATE OR REPLACE TABLE kpi_monthly AS
SELECT DATE_TRUNC('month', order_date) AS month,
       ROUND(SUM(order_value), 2)      AS revenue,
       COUNT(*)                        AS orders,
       COUNT(DISTINCT customer_id)     AS customers,
       ROUND(AVG(order_value), 2)      AS avg_order_value
FROM orders
GROUP BY DATE_TRUNC('month', order_date);

-- 3. KPIs for the whole period
CREATE OR REPLACE TABLE kpi_summary AS
WITH per_customer AS (
    SELECT customer_id,
           COUNT(*)         AS order_count,
           SUM(order_value) AS total_spend
    FROM orders
    GROUP BY customer_id
)
SELECT ROUND(SUM(total_spend), 2) AS revenue,
       SUM(order_count)           AS orders,
       COUNT(*)                   AS customers,
       ROUND(SUM(total_spend) / SUM(order_count), 2) AS avg_order_value,
       ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS repeat_rate_pct,
       ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN total_spend ELSE 0 END)
             / SUM(total_spend), 1) AS repeat_revenue_pct
FROM per_customer;