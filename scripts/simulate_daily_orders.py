"""TODO: Mô phỏng đơn hàng phát sinh hàng ngày trong meridian_source.

Nhiệm vụ:
- Chọn bản ghi theo order_purchase_timestamp cho từng ngày batch.
- Chọn toàn bộ order_items thuộc các đơn đã chọn.
- Gắn source_loaded_at và source_batch_date.
- Đảm bảo chạy lại cùng batch không tạo trùng dữ liệu.
- Hỗ trợ tham số start_date và end_date để backfill.
"""
