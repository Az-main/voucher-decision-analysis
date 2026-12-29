-- 1. Two cut-off dates, one year apart, so both cover the same season
CREATE OR REPLACE TABLE churn_dates AS
SELECT * FROM (VALUES ('train', DATE '2010-09-10'),
                      ('test',  DATE '2011-09-10')) AS t(part, cutoff);

-- 2. What we knew about each customer on the cut-off date (last 9 months only)
CREATE OR REPLACE TABLE churn_features AS
WITH known AS (
    SELECT d.part, d.cutoff, s.customer_id,
           DATE_DIFF('day', CAST(MAX(s.invoice_date) AS DATE), d.cutoff) AS recency_days,
           DATE_DIFF('day', CAST(MIN(s.invoice_date) AS DATE), d.cutoff) AS first_order_days,
           COUNT(DISTINCT s.invoice)    AS orders,
           SUM(s.revenue)               AS spend,
           COUNT(DISTINCT s.stock_code) AS products
    FROM final_sales AS s
    JOIN churn_dates AS d
      ON  s.invoice_date <  d.cutoff
      AND s.invoice_date >= d.cutoff - INTERVAL 9 MONTH
    GROUP BY d.part, d.cutoff, s.customer_id
    -- quiet for more than 6 months = already gone, so leave them out
    HAVING MAX(s.invoice_date) >= d.cutoff - INTERVAL 6 MONTH
)
-- 3. Churned = no order in the 91 days after the cut-off date
SELECT k.*,
       CASE WHEN EXISTS (
           SELECT 1
           FROM final_sales AS f
           WHERE f.customer_id  = k.customer_id
             AND f.invoice_date >= k.cutoff
             AND f.invoice_date <  k.cutoff + INTERVAL 91 DAY
       ) THEN 0 ELSE 1 END AS churned
FROM known AS k;