SELECT order_item_key AS violating_fact_key
FROM {{ ref('fct_order_items') }} AS fact
WHERE customer_key IS NULL
   OR seller_key IS NULL
   OR product_key IS NULL
   OR date_key IS NULL
