-- 1. One readable name per product code
CREATE OR REPLACE TABLE product_names AS
SELECT stock_code,
       regexp_replace(mode(trim(description)), '\s+', ' ', 'g') AS product
FROM final_sales
GROUP BY stock_code;

-- 2. One row per product per order (how many pieces doesn't matter)
CREATE OR REPLACE TABLE basket_items AS
SELECT invoice, stock_code, MIN(CAST(invoice_date AS DATE)) AS order_date
FROM final_sales
GROUP BY invoice, stock_code;

-- 3. Popular products only: in at least 2% of all orders
CREATE OR REPLACE TABLE popular_items AS
SELECT stock_code, COUNT(*) AS orders_with_product
FROM basket_items
GROUP BY stock_code
HAVING COUNT(*) >= 0.02 * (SELECT COUNT(DISTINCT invoice) FROM basket_items);