-- 1. Staging: same rows, simpler column names
CREATE OR REPLACE TABLE stg_sales AS
SELECT sheet,
       Invoice                        AS invoice,
       StockCode                      AS stock_code,
       Description                    AS description,
       Quantity                       AS quantity,
       InvoiceDate                    AS invoice_date,
       Price                          AS price,
       CAST("Customer ID" AS INTEGER) AS customer_id,
       Country                        AS country
FROM 'data/interim/online_retail_raw.parquet';

-- 2. Give every row one status: kept, or the first reason to remove it
CREATE OR REPLACE TABLE sales_flagged AS
WITH numbered AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY sheet, invoice, stock_code, description, quantity,
                            invoice_date, price, customer_id, country
           ) AS copy_no
    FROM stg_sales
)
SELECT *,
       CASE
           WHEN sheet = 'Year 2009-2010'
                AND invoice_date >= '2010-12-01'            THEN '1 In both sheets'
           WHEN copy_no > 1                                 THEN '2 Exact duplicate'
           WHEN customer_id IS NULL                         THEN '3 No customer ID'
           WHEN invoice LIKE 'C%'                           THEN '4 Cancelled'
           WHEN quantity <= 0 OR price <= 0                 THEN '5 Zero or negative'
           WHEN NOT regexp_matches(stock_code, '^[0-9]{5}') THEN '6 Not a product'
           ELSE '7 Kept'
       END AS status
FROM numbered;

-- 3. Clean table: kept rows only, plus revenue
CREATE OR REPLACE TABLE clean_sales AS
SELECT invoice, stock_code, description, quantity, invoice_date, price,
       customer_id, country,
       quantity * price AS revenue
FROM sales_flagged
WHERE status = '7 Kept';