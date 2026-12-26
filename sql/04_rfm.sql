-- 1. One row per customer: recency, frequency, monetary, scores and segment
CREATE OR REPLACE TABLE rfm AS
WITH per_customer AS (
    -- 10 Dec 2011 is the day after the last order in the data
    SELECT customer_id,
           DATE_DIFF('day', CAST(MAX(order_date) AS DATE), DATE '2011-12-10') AS recency_days,
           COUNT(*)                   AS frequency,
           ROUND(SUM(order_value), 2) AS monetary
    FROM orders
    GROUP BY customer_id
),
scored AS (
    -- Recency and monetary: five nearly equal groups
    -- Frequency: fixed bands, because many customers have the same count
    SELECT *,
           CAST(CEIL(5 * CUME_DIST() OVER (ORDER BY recency_days DESC)) AS INTEGER) AS r_score,
           CASE WHEN frequency = 1  THEN 1
                WHEN frequency = 2  THEN 2
                WHEN frequency <= 4 THEN 3
                WHEN frequency <= 7 THEN 4
                ELSE 5 END AS f_score,
           CAST(CEIL(5 * CUME_DIST() OVER (ORDER BY monetary)) AS INTEGER) AS m_score
    FROM per_customer
)
SELECT *,
       CASE WHEN r_score >= 4 AND f_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
            WHEN r_score >= 4 AND f_score = 1  THEN 'New'
            WHEN r_score >= 3                  THEN 'Occasional'
            WHEN f_score >= 3                  THEN 'At risk'
            ELSE 'Lost' END AS segment
FROM scored;

-- 2. Size and value of each segment
CREATE OR REPLACE TABLE rfm_segments AS
SELECT segment,
       COUNT(*)                                                     AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)           AS customer_pct,
       ROUND(SUM(monetary), 2)                                      AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_pct,
       MEDIAN(recency_days)                                         AS median_days_since_order,
       MEDIAN(frequency)                                            AS median_orders,
       ROUND(MEDIAN(monetary), 2)                                   AS median_spend
FROM rfm
GROUP BY segment;