# Meridian Retail DWH

Kho khung cấu trúc cho đồ án ELT bán lẻ end-to-end sử dụng Native PostgreSQL, Apache Airflow, dbt Core, Docker và Power BI.

## Trạng thái dự án

Repository hiện ở giai đoạn khung scaffolding và đang chuẩn bị triển khai. Các thư mục và file dưới đây đã tạo sẵn cấu trúc phát triển, nhưng chưa có logic nghiệp vụ thực tế.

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

## Mốc phát triển đầu tiên

1. Khởi tạo database PostgreSQL và các bảng nguồn.
2. Cấu hình Docker và kết nối từ container tới database native trên host.
3. Thêm nạp seed và mô phỏng dữ liệu batch hàng ngày.
4. Triển khai extract vào Bronze kèm metadata batch.
5. Triển khai model và test dbt cho Silver/SCD2/Gold.
6. Triển khai Airflow DAG và pipeline audit log.
7. Xây dashboard Power BI và chụp ảnh bằng chứng.

## Cấu hình môi trường local

Trước khi triển khai:

1. Sao chép `.env.example` thành `.env` và điền thông tin đăng nhập local thật.
2. Khởi động hoặc kiểm tra kết nối Native PostgreSQL và DBeaver.
3. Tải dataset Olist vào thư mục `data/`.
4. Chạy các SQL initialization scripts.
5. Hoàn thiện cấu hình service trong Docker Compose.
6. Hoàn thiện dbt `profiles.yml` và các model.

## Quy tắc file

Phần lớn file code/config trong nhánh này là scaffolding có chủ đích. Mỗi file chứa ghi chú TODO mô tả công việc cần viết tiếp. Repository sử dụng nhánh `demo` để lập trình và cập nhật tài liệu; nhánh `main` giữ làm baseline.