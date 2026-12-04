{% snapshot snapshot_customers %}

-- TODO: Chọn thuộc tính customer từ model customer của Silver.
-- TODO: Dùng customer_unique_id làm unique_key.
-- TODO: Chọn check hoặc timestamp strategy và tài liệu hóa cột effective/expired.
-- TODO: Định nghĩa target_schema để lưu snapshot.

{{ config(
    target_schema='silver',
    unique_key='customer_unique_id',
    strategy='check',
    check_cols=[]
) }}

select
    null::text as customer_unique_id,
    null::text as placeholder
where false

{% endsnapshot %}
