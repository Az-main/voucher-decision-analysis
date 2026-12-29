-- One row per customer group and offer: buyers with the e-mail and without any e-mail
CREATE OR REPLACE TABLE offer_rates AS
SELECT w.last_purchase,
       w.email_group AS offer,
       w.customers   AS n_with,
       w.buyers      AS buyers_with,
       c.customers   AS n_without,
       c.buyers      AS buyers_without
FROM campaign_groups AS w
JOIN campaign_groups AS c
  ON  c.last_purchase = w.last_purchase
  AND c.email_group   = 'No e-mail'
WHERE w.email_group   <> 'No e-mail'
  AND w.last_purchase <> 'Everyone';