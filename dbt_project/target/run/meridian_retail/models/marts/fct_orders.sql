
  
    

  create  table "meridian_dwh"."gold"."fct_orders__dbt_tmp"
  
  
    as
  
  (
    

WITH orders AS (
    SELECT *
    FROM "meridian_dwh"."silver"."int_orders_enriched"
),

customers AS (
    SELECT
        customer_key,
        customer_unique_id
    FROM "meridian_dwh"."gold"."dim_customers"
),

dates AS (
    SELECT
        date_key,
        full_date
    FROM "meridian_dwh"."gold"."dim_date"
)

SELECT
    MD5(orders.order_id) AS order_key,
    orders.order_id,
    customers.customer_key,
    dates.date_key,

    orders.order_status,
    orders.item_count,
    orders.product_value,
    orders.freight_value,
    orders.gross_order_value,
    orders.payment_count,
    orders.payment_value,
    orders.max_payment_installments,
    orders.review_count,
    orders.average_review_score,

    orders.order_purchase_timestamp,
    orders.order_approved_at,
    orders.order_delivered_carrier_date,
    orders.order_delivered_customer_date,
    orders.order_estimated_delivery_date,

    orders.source_loaded_at,
    orders.source_batch_date,
    orders._batch_id,
    orders._ingested_at,
    orders._source_table
FROM orders
LEFT JOIN customers
    ON orders.customer_unique_id = customers.customer_unique_id
LEFT JOIN dates
    ON orders.source_batch_date = dates.full_date
  );
  