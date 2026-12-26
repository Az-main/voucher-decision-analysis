-- 1. Match each cancellation to the customer's latest earlier sale
CREATE OR REPLACE TABLE reversed_sales AS
WITH matches AS (
    SELECT s.invoice, s.stock_code, s.quantity, s.price, s.customer_id,
           ROW_NUMBER() OVER (
               PARTITION BY c.invoice, c.stock_code, c.quantity, c.price
               ORDER BY s.invoice_date DESC, s.invoice DESC
           ) AS match_no
    FROM sales_flagged AS c
    JOIN clean_sales   AS s
      ON  s.customer_id  = c.customer_id
      AND s.invoice_date <= c.invoice_date
      AND (
            -- same product, quantity and price
            (s.stock_code = c.stock_code
             AND s.quantity = -c.quantity
             AND s.price = c.price)
            -- or a large manual credit for exactly the same amount
         OR (c.stock_code = 'M'
             AND s.revenue >= 1000
             AND ROUND(s.revenue, 2) = ROUND(-c.quantity * c.price, 2))
          )
    WHERE c.status = '4 Cancelled'
)
SELECT DISTINCT invoice, stock_code, quantity, price, customer_id
FROM matches
WHERE match_no = 1;

-- 2. Final table: clean sales without the reversed ones
CREATE OR REPLACE TABLE final_sales AS
SELECT s.*
FROM clean_sales AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM reversed_sales AS r
    WHERE r.invoice     = s.invoice
      AND r.stock_code  = s.stock_code
      AND r.quantity    = s.quantity
      AND r.price       = s.price
      AND r.customer_id = s.customer_id
);