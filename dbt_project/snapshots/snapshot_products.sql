{% snapshot snapshot_products %}

{{ config(
    target_schema='silver',
    unique_key='product_id',
    strategy='check',
    check_cols=[
            'product_category_name',
            'product_category_name_english',
            'product_name_lenght',
            'product_description_lenght',
            'product_photos_qty',
            'product_weight_g',
            'product_length_cm',
            'product_height_cm',
            'product_width_cm'
        ]
) }}

SELECT
    product_id,
    product_category_name,
    product_category_name_english,
    product_name_lenght,
    product_description_lenght,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM {{ ref('stg_products') }}

{% endsnapshot %}
