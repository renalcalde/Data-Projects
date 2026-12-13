
--==================================================================
-- WAREHOUSE AND RETAIL SALES:
-- 06. Export
-- Download the product_sales and product as CSV for Tableau
--==================================================================

COPY product_sales TO '/tmp/product_sales.csv' WITH (FORMAT csv, HEADER true);

COPY products TO '/tmp/products.csv' WITH (FORMAT csv, HEADER true);
