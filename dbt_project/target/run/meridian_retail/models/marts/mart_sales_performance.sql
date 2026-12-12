
  
    

  create  table "meridian_dwh"."gold"."mart_sales_performance__dbt_tmp"
  
  
    as
  
  (
    

WITH sales AS (
    SELECT
        items.order_id,
        items.order_item_id,
        items.price,
        items.freight_value,
        items.item_gross_value,
        dates.year_number,
        dates.year_month,
        dates.month_name,
        dates.quarter_number,
        products.product_category_name_english,
        sellers.seller_id,
        sellers.seller_state
    FROM "meridian_dwh"."gold"."fct_order_items" AS items
    LEFT JOIN "meridian_dwh"."gold"."dim_date" AS dates 
        ON items.date_key = dates.date_key
    LEFT JOIN "meridian_dwh"."gold"."dim_products" AS products
        ON items.product_key = products.product_key
    LEFT JOIN "meridian_dwh"."gold"."dim_sellers" AS sellers
        ON items.seller_key = sellers.seller_key
)

SELECT
    year_number,
    quarter_number,
    year_month,
    month_name,
    COALESCE(product_category_name_english, 'Unknown') AS product_category,
    seller_id,
    seller_state,

    COUNT(DISTINCT order_id) AS order_count,
    COUNT(order_item_id) AS item_count,
    ROUND(SUM(price)::numeric, 2) AS product_revenue,
    ROUND(SUM(freight_value)::numeric, 2) AS freight_revenue,
    ROUND(SUM(item_gross_value)::numeric, 2) AS gross_revenue,
    ROUND(AVG(price)::numeric, 2) AS average_item_price

FROM sales
GROUP BY
    year_number,
    quarter_number,
    year_month,
    month_name,
    product_category_name_english,
    seller_id,
    seller_state
  );
  