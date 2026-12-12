SELECT order_item_key AS violating_order_item
FROM "meridian_dwh"."gold"."fct_order_items"
WHERE price IS NULL
   OR freight_value IS NULL
   OR price < 0
   OR freight_value < 0