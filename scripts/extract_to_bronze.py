"""TODO: Extract tăng dần từ source vào meridian_dwh.bronze.

Nhiệm vụ:
- Nhận batch_id và ngày batch làm tham số.
- Extract orders theo purchase timestamp và order_items theo order_id liên quan.
- Giữ giá trị gần nguyên trạng và quy ước timezone trong Bronze.
- Thêm metadata ingested_at, batch_id và source_table.
- Hỗ trợ re-run/replay partition mà không tạo bản ghi trùng.
"""
