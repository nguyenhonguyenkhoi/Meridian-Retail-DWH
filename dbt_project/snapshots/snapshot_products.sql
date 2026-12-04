{% snapshot snapshot_products %}

-- TODO: Chọn thuộc tính product từ model product của Silver.
-- TODO: Dùng product_id làm unique_key.
-- TODO: Chỉ snapshot các thay đổi thực của category hoặc thuộc tính vật lý.

{{ config(
    target_schema='silver',
    unique_key='product_id',
    strategy='check',
    check_cols=[]
) }}

select
    null::text as product_id,
    null::text as placeholder
where false

{% endsnapshot %}
