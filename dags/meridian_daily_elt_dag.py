"""TODO: Tạo Apache Airflow DAG cho pipeline ELT hàng ngày của Meridian.

Các task dự kiến:
1. Seed hoặc mô phỏng dữ liệu nguồn.
2. Extract bản ghi thay đổi vào Bronze kèm metadata batch.
3. Chạy incremental model và test Silver bằng dbt.
4. Build fact, dimension và mart trong Gold.
5. Chạy Gold test và reconciliation.
6. Ghi metric DAG/task vào gold.pipeline_audit_logs.

DAG phải hỗ trợ retries, backfill, logging khi all_done và circuit breaker cho Silver test.
"""

# TODO: Thêm import DAG, default_args và khai báo thứ tự phụ thuộc task.
