"""TODO: Seed dữ liệu Olist vào meridian_source.

Nhiệm vụ:
- Đọc các file CSV trong thư mục data/.
- Nạp customers, orders, order_items, products và category translation.
- Dùng insert/upsert idempotent.
- Thêm metadata source_loaded_at và source_batch_date.
- Kiểm tra số dòng và foreign key bắt buộc trước khi kết thúc.
"""
