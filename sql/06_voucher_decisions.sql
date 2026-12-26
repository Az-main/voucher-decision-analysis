CREATE OR REPLACE TABLE voucher_decisions AS
WITH rates AS (
    -- Buying rates with and without the message, from the A/B test
    SELECT last_purchase,
           MAX(CASE WHEN email_group = 'Men''s e-mail' THEN customers END) AS n_with,
           MAX(CASE WHEN email_group = 'No e-mail'     THEN customers END) AS n_without,
           MAX(CASE WHEN email_group = 'Men''s e-mail' THEN buyers * 1.0 / customers END) AS rate_with,
           MAX(CASE WHEN email_group = 'No e-mail'     THEN buyers * 1.0 / customers END) AS rate_without
    FROM campaign_groups
    GROUP BY last_purchase
),
scenarios AS (
    -- Order sizes and margins are our assumptions, not real shop data
    -- Voucher: 15% back, up to Tk 100. Message: free, Tk 0.30 or Tk 0.70
    SELECT order_size, margin_pct, message_cost,
           LEAST(0.15 * order_size, 100)   AS voucher,
           order_size * margin_pct / 100.0 AS margin_tk
    FROM (VALUES (599), (1000), (2000)) AS o(order_size)
    CROSS JOIN (SELECT UNNEST(RANGE(15, 36)) AS margin_pct) AS m
    CROSS JOIN (VALUES (0.0), (0.3), (0.7)) AS c(message_cost)
),
profit AS (
    SELECT *,
           -- Margin on extra buyers, minus vouchers for all buyers, minus messages
           1000 * ((rate_with - rate_without) * margin_tk
                   - rate_with * voucher
                   - message_cost) AS profit_per_1000,
           -- Half the width of the 95% range
           1000 * 1.96 * SQRT(
               POWER(margin_tk - voucher, 2) * rate_with * (1 - rate_with) / n_with
               + POWER(margin_tk, 2) * rate_without * (1 - rate_without) / n_without
           ) AS plus_minus,
           100 * (rate_with * voucher + message_cost)
               / ((rate_with - rate_without) * order_size) AS margin_needed_pct
    FROM rates CROSS JOIN scenarios
)
SELECT last_purchase, order_size, margin_pct, voucher, message_cost,
       ROUND(profit_per_1000, 0)              AS profit_per_1000,
       ROUND(profit_per_1000 - plus_minus, 0) AS profit_low,
       ROUND(profit_per_1000 + plus_minus, 0) AS profit_high,
       ROUND(margin_needed_pct, 1)            AS margin_needed_pct,
       CASE WHEN profit_per_1000 - plus_minus > 0 THEN 'Give'
            WHEN profit_per_1000 + plus_minus < 0 THEN 'Skip'
            ELSE 'Test' END AS decision
FROM profit;