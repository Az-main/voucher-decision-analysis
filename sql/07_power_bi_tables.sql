-- 1. Calendar: one row per day
CREATE OR REPLACE TABLE pbi_dates AS
SELECT CAST(d AS DATE)                      AS date,
       YEAR(d)                              AS year,
       MONTH(d)                             AS month_number,
       STRFTIME(d, '%b')                    AS month_name,
       CAST(DATE_TRUNC('month', d) AS DATE) AS month_start
FROM RANGE(TIMESTAMP '2009-01-01', TIMESTAMP '2012-01-01', INTERVAL 1 DAY) AS t(d);

-- 2. Orders: one row per order
CREATE OR REPLACE TABLE pbi_orders AS
SELECT invoice,
       customer_id,
       CAST(order_date AS DATE) AS order_date,
       CAST(items AS BIGINT)    AS items,
       ROUND(order_value, 2)    AS order_value
FROM orders;

-- 3. Customers: one row per customer, with the RFM segment
CREATE OR REPLACE TABLE pbi_customers AS
SELECT customer_id, recency_days, frequency, monetary,
       r_score, f_score, m_score, segment,
       CASE segment WHEN 'Champions'  THEN 1
                    WHEN 'Loyal'      THEN 2
                    WHEN 'Occasional' THEN 3
                    WHEN 'New'        THEN 4
                    WHEN 'At risk'    THEN 5
                    ELSE 6 END AS segment_order
FROM rfm;

-- 4. Campaign: one row per group, with the truly new share and its 95% range
CREATE OR REPLACE TABLE pbi_campaign AS
WITH g AS (
    SELECT last_purchase,
           MAX(CASE WHEN email_group = 'Men''s e-mail' THEN customers END) AS customers_with,
           MAX(CASE WHEN email_group = 'Men''s e-mail' THEN buyers END)    AS buyers_with,
           MAX(CASE WHEN email_group = 'No e-mail'     THEN customers END) AS customers_without,
           MAX(CASE WHEN email_group = 'No e-mail'     THEN buyers END)    AS buyers_without
    FROM campaign_groups
    GROUP BY last_purchase
),
r AS (
    SELECT *,
           buyers_with * 1.0 / customers_with       AS rate_with,
           buyers_without * 1.0 / customers_without AS rate_without,
           SQRT(1.0 / buyers_with - 1.0 / customers_with
                + 1.0 / buyers_without - 1.0 / customers_without) AS se
    FROM g
)
SELECT last_purchase,
       CASE last_purchase WHEN '1-3 months'  THEN 1
                          WHEN '4-8 months'  THEN 2
                          WHEN '9-12 months' THEN 3
                          ELSE 4 END                  AS group_order,
       customers_with,
       CAST(buyers_with AS BIGINT)                    AS buyers_with,
       customers_without,
       CAST(buyers_without AS BIGINT)                 AS buyers_without,
       rate_with,
       rate_without,
       1 - rate_without / rate_with                   AS truly_new,
       1 - rate_without / rate_with * EXP(1.96 * se)  AS truly_new_low,
       1 - rate_without / rate_with * EXP(-1.96 * se) AS truly_new_high
FROM r;