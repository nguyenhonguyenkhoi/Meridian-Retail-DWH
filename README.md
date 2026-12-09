# Meridian Retail DWH

Meridian Retail DWH là đồ án ELT end-to-end mô phỏng dữ liệu bán lẻ bằng Native PostgreSQL, Python, dbt Core, Apache Airflow, Docker và Power BI.

## Trạng thái dự án

Pipeline Bronze-Silver-Gold, snapshots, Airflow orchestration, data quality tests và dashboard Power BI đã được triển khai.

## Kiến trúc

```text
Olist CSV / source simulation
  -> meridian_source (PostgreSQL OLTP)
  -> Python extract/load
  -> meridian_dwh.bronze
  -> dbt Silver models and quality tests
  -> dbt Gold star schema and marts
  -> Power BI

Airflow coordinates tasks and writes pipeline telemetry to gold.pipeline_audit_logs.
```

## Các thư mục chính

- `sql_init/`: Khởi tạo database, schema, bảng nguồn và bảng audit.
- `scripts/`: Các entry point Python dùng seed, mô phỏng batch hàng ngày, extract vào Bronze, ghi log và reconciliation.
- `dags/`: DAG điều phối luồng bằng Apache Airflow.
- `dbt_project/`: Model dbt, snapshot, test, macro và cấu hình project.
- `docker/`: Cấu hình image Airflow tùy chỉnh.
- `bi_dashboard/`: File Power BI và ảnh chụp bằng chứng triển khai.
- `data/`: File CSV Kaggle tải về máy; thư mục này được Git bỏ qua.
- `tests/`: Unit test và integration test bằng Python.
- `.github/workflows/`: Luồng CI kiểm tra mã nguồn.

## Quy ước triển khai

- `meridian_source` là database mô phỏng hệ thống OLTP/nguồn.
- `meridian_dwh` chứa các schema `bronze`, `silver` và `gold`.
- Bronze giữ giá trị gần nguyên trạng và bổ sung metadata batch/ingestion.
- Silver làm sạch, ép kiểu, khử trùng và chuẩn hóa dữ liệu.
- Gold triển khai bảng fact, dimension và mart phân tích.
- `customer_unique_id` là business key của khách hàng; `customer_id` là mã khách hàng gắn với từng đơn.
- `order_purchase_timestamp` là mốc batch hàng ngày chính của đơn hàng Olist.
- `order_items` được nạp lại hoặc thay thế theo tập `order_id` thuộc batch.
- Timestamp nguồn quy ước theo múi giờ Brazil (`America/Sao_Paulo`) và được chuẩn hóa ở Silver.
- Job incremental/re-run phải idempotent và hỗ trợ backfill.
- Khi Silver test thất bại, pipeline dừng trước khi build Gold; reconciliation và Gold test xác định dữ liệu có thể xuất bản hay không.

## Trạng thái triển khai

1. PostgreSQL source và DWH đã được khởi tạo.
2. Bronze extract, batch metadata và reconciliation đã hoạt động.
3. dbt staging, intermediate, dimensions, facts và marts đã build/test.
4. Customer, product và seller snapshots triển khai SCD2.
5. Docker và Airflow điều phối toàn pipeline ELT.
6. Pipeline audit được ghi vào `gold.pipeline_audit_logs`.
7. Power BI dashboard gồm hai trang Sales và Delivery SLA, đã lưu file và ảnh chụp trong `bi_dashboard/`.

## Cấu hình môi trường local

1. Sao chép `.env.example` thành `.env` và điền password PostgreSQL local.
2. Kiểm tra database `meridian_source` và `meridian_dwh` trong PostgreSQL.
3. Tải dataset Olist vào `data/` nếu cần nạp source mới.
4. Chạy `make setup` hoặc cài dependency thủ công.
5. Chạy `make dbt-build` để build và test dbt.
6. Chạy `make airflow-up` để khởi động Docker Compose và mở `http://localhost:8080`.

## Power BI

- File dashboard: [`bi_dashboard/bi_dashboard.pbix`](bi_dashboard/bi_dashboard.pbix).
- Ảnh trang Sales và Delivery SLA: `bi_dashboard/screenshots/`.
- Kết nối Power BI Desktop tới PostgreSQL `localhost:5432`, database `meridian_dwh`, rồi import các bảng Gold.

## Quy tắc repository

- Không lưu password thật, secret hoặc dữ liệu CSV nguồn trong Git.
- Cấu hình local được giữ trong `.env`, còn `.env.example` chỉ chứa tên biến và giá trị mẫu.
- Chạy test Python trước khi gửi thay đổi và chạy dbt build trước khi xuất bản dữ liệu Gold.
- Bằng chứng vận hành được lưu trong `docs/screenshots/`.