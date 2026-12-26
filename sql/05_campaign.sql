-- 1. One row per customer, with clear names
-- 6,562 rows repeat another row. There is no customer ID, so they may be
-- different people with the same values. We keep them.
CREATE OR REPLACE TABLE campaign AS
SELECT recency AS months_since_purchase,
       CASE WHEN recency <= 3 THEN '1-3 months'
            WHEN recency <= 8 THEN '4-8 months'
            ELSE '9-12 months' END AS last_purchase,
       history    AS past_spend,
       mens       AS bought_mens,
       womens     AS bought_womens,
       newbie     AS new_customer,
       channel,
       CASE WHEN zip_code = 'Surburban' THEN 'Suburban' ELSE zip_code END AS area,
       CASE segment WHEN 'Mens E-Mail'   THEN 'Men''s e-mail'
                    WHEN 'Womens E-Mail' THEN 'Women''s e-mail'
                    ELSE 'No e-mail' END AS email_group,
       visit      AS visited,
       conversion AS bought,
       spend
FROM read_csv('data/raw/hillstrom/hillstrom_email_2008.csv');

-- 2. Results for each group, plus everyone together
CREATE OR REPLACE TABLE campaign_groups AS
SELECT COALESCE(last_purchase, 'Everyone')      AS last_purchase,
       email_group,
       COUNT(*)                                 AS customers,
       SUM(bought)                              AS buyers,
       ROUND(100.0 * SUM(bought) / COUNT(*), 2) AS buying_rate_pct,
       ROUND(AVG(spend), 2)                     AS avg_spend
FROM campaign
GROUP BY GROUPING SETS ((last_purchase, email_group), (email_group));