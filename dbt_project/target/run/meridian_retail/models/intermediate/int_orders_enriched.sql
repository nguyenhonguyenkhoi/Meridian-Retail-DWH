
  create view "meridian_dwh"."silver"."int_orders_enriched__dbt_tmp"
    
    
  as (
    WITH orders AS (
    SELECT *
    FROM "meridian_dwh"."silver"."stg_orders"
),

customers AS (
    SELECT *
    FROM "meridian_dwh"."silver"."stg_customers"
),

item_metrics AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS product_value,
        SUM(freight_value) AS freight_value
    FROM "meridian_dwh"."silver"."stg_order_items"
    GROUP BY order_id
),

payment_metrics AS (
    SELECT
        order_id,
        COUNT(*) AS payment_count,
        SUM(payment_value) AS payment_value,
        MAX(payment_installments) AS max_payment_installments
    FROM "meridian_dwh"."silver"."stg_order_payments"
    GROUP BY order_id
),

review_metrics AS (
    SELECT
        order_id,
        COUNT(*) AS review_count,
        AVG(review_score) AS average_review_score
    FROM "meridian_dwh"."silver"."stg_order_reviews"
    GROUP BY order_id
)

SELECT
    orders.order_id,
    orders.customer_id,
    customers.customer_unique_id,
    customers.customer_zip_code_prefix,
    customers.customer_city,
    customers.customer_state,
    orders.order_status,

    orders.order_purchase_timestamp,
    orders.order_approved_at,
    orders.order_delivered_carrier_date,
    orders.order_delivered_customer_date,
    orders.order_estimated_delivery_date,

    COALESCE(item_metrics.item_count, 0) AS item_count,
    COALESCE(item_metrics.product_value, 0) AS product_value,
    COALESCE(item_metrics.freight_value, 0) AS freight_value,
    COALESCE(item_metrics.product_value, 0)
        + COALESCE(item_metrics.freight_value, 0) AS gross_order_value,

    COALESCE(payment_metrics.payment_count, 0) AS payment_count,
    COALESCE(payment_metrics.payment_value, 0) AS payment_value,
    payment_metrics.max_payment_installments,

    COALESCE(review_metrics.review_count, 0) AS review_count,
    review_metrics.average_review_score,

    orders.source_loaded_at,
    orders.source_batch_date,
    orders._batch_id,
    orders._ingested_at,
    orders._source_table
FROM orders
LEFT JOIN customers
    ON orders.customer_id = customers.customer_id
LEFT JOIN item_metrics
    ON orders.order_id = item_metrics.order_id
LEFT JOIN payment_metrics
    ON orders.order_id = payment_metrics.order_id
LEFT JOIN review_metrics
    ON orders.order_id = review_metrics.order_id
  );