-- 1. One row per customer per shopping day
CREATE OR REPLACE TABLE customer_days AS
SELECT customer_id,
       CAST(invoice_date AS DATE) AS order_day,
       SUM(revenue)               AS day_value
FROM final_sales
GROUP BY customer_id, CAST(invoice_date AS DATE);

-- 2. Model inputs (in weeks) at two cut-off dates:
--    'check' = first 18 months, so the last 6 months can test the model
--    'full'  = all the data, for the final forecast
CREATE OR REPLACE TABLE value_input AS
WITH cutoffs AS (
    SELECT * FROM (VALUES ('check', DATE '2011-06-10'),
                          ('full',  DATE '2011-12-10')) AS t(part, cutoff)
),
known AS (
    SELECT c.part, c.cutoff, d.*,
           MIN(d.order_day) OVER (PARTITION BY c.part, d.customer_id) AS first_day
    FROM customer_days AS d
    JOIN cutoffs AS c ON d.order_day < c.cutoff
)
SELECT part, customer_id,
       COUNT(*) - 1                                           AS frequency,
       DATE_DIFF('day', MIN(order_day), MAX(order_day)) / 7.0 AS recency,
       DATE_DIFF('day', MIN(order_day), MIN(cutoff)) / 7.0    AS age,
       COALESCE(AVG(day_value) FILTER (WHERE order_day > first_day), 0) AS repeat_value,
       SUM(day_value)                                         AS past_spend
FROM known
GROUP BY part, customer_id;

-- 3. What the 'check' customers really did in the last 6 months
CREATE OR REPLACE TABLE value_actual AS
SELECT i.customer_id,
       COUNT(d.order_day)            AS actual_purchases,
       COALESCE(SUM(d.day_value), 0) AS actual_revenue
FROM value_input AS i
LEFT JOIN customer_days AS d
  ON  d.customer_id = i.customer_id
  AND d.order_day  >= DATE '2011-06-10'
WHERE i.part = 'check'
GROUP BY i.customer_id;