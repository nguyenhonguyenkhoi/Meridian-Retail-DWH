{{ config(materialized='table') }}

SELECT
    MD5(customer_unique_id) AS customer_key,
    customer_unique_id,
    customer_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM {{ ref('snapshot_customers') }}
WHERE dbt_valid_to IS NULL
