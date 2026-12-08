{% snapshot snapshot_customers %}

{{ config(
    target_schema='silver',
    unique_key='customer_unique_id',
    strategy='check',
    check_cols=[
            'customer_zip_code_prefix',
            'customer_city',
            'customer_state'
        ]
) }}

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
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM ranked_customers
WHERE customer_rank = 1

{% endsnapshot %}
