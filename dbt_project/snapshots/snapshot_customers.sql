{% snapshot snapshot_customers %}

{{ config(
    target_schema='silver',
    unique_key='customer_unique_id',
    strategy='check',
    check_cols='all'
) }}

select
    null::text as customer_unique_id,
    null::text as placeholder
where false

{% endsnapshot %}
