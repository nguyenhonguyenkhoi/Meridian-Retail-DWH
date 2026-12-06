{{ config(materialized='table') }}

WITH ranked_customers AS (
    SELECT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix,
        customer_city,
        customer_state,
        ROW_NUMBER() OVER (
            PARTITION BY customer_unique_id
            ORDER BY customer_id
        ) AS customer_rank
    FROM {{ ref('stg_customers') }}
)

SELECT
    MD5(customer_unique_id) AS customer_key,
    customer_unique_id,
    customer_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM ranked_customers
WHERE customer_rank = 1
