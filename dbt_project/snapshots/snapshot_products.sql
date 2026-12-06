{% snapshot snapshot_products %}

{{ config(
    target_schema='silver',
    unique_key='product_id',
    strategy='check',
    check_cols='all'
) }}

select
    null::text as product_id,
    null::text as placeholder
where false

{% endsnapshot %}
