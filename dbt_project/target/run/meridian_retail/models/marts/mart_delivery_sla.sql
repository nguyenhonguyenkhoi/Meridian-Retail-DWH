
  
    

  create  table "meridian_dwh"."gold"."mart_delivery_sla__dbt_tmp"
  
  
    as
  
  (
    

WITH delivery AS (
    SELECT
        orders.order_key,
        orders.order_id,
        orders.order_status,
        orders.order_purchase_timestamp,
        orders.order_approved_at,
        orders.order_delivered_customer_date,
        orders.order_estimated_delivery_date,
        dates.year_number,
        dates.year_month,
        dates.month_name,
        customers.customer_state
    FROM "meridian_dwh"."gold"."fct_orders" AS orders
    LEFT JOIN "meridian_dwh"."gold"."dim_customers" AS customers
        ON orders.customer_key = customers.customer_key
    LEFT JOIN "meridian_dwh"."gold"."dim_date" AS dates
        ON orders.date_key = dates.date_key
)

SELECT
    order_key,
    order_id,
    order_status,
    year_number,
    year_month,
    month_name,
    customer_state,

    order_purchase_timestamp,
    order_approved_at,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
        THEN DATE_PART('day', order_delivered_customer_date - order_purchase_timestamp)
    END AS delivery_days,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
            AND order_approved_at IS NOT NULL
        THEN DATE_PART('day', order_delivered_customer_date - order_approved_at)
    END AS approval_to_delivery_days,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
            AND order_estimated_delivery_date IS NOT NULL
        THEN DATE_PART('day', order_delivered_customer_date - order_estimated_delivery_date)
    END AS delivery_variance_days,

    CASE
        WHEN order_delivered_customer_date IS NULL THEN 'Not delivered'
        WHEN order_estimated_delivery_date IS NULL THEN 'Unknown'
        WHEN order_delivered_customer_date <= order_estimated_delivery_date THEN 'On time'
        ELSE 'Late'
    END AS delivery_status,

    CASE
        WHEN order_delivered_customer_date IS NULL THEN FALSE
        WHEN order_estimated_delivery_date IS NULL THEN FALSE
        ELSE order_delivered_customer_date <= order_estimated_delivery_date
    END AS is_on_time
FROM delivery
  );
  