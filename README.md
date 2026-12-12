# Meridian Retail DWH

Meridian Retail DWH là project cá nhân xây dựng data warehouse bán lẻ end-to-end trên bộ dữ liệu Olist. Project sử dụng PostgreSQL cho source và warehouse, Python cho batch ingestion/reconciliation, dbt Core cho transformation và testing, Apache Airflow/Docker cho orchestration, và Power BI cho phân tích.

Mục tiêu là đưa dữ liệu từ các bảng giao dịch nguồn qua kiến trúc Bronze-Silver-Gold, giữ khả năng truy vết theo batch, kiểm tra chất lượng trước khi xuất bản và cung cấp các bảng phân tích có thể dùng trực tiếp trong dashboard.

## Trạng thái và phạm vi

- 19 dbt models: 9 staging, 2 intermediate và 8 Gold models.
- 3 dbt snapshots theo dõi lịch sử thuộc tính customer, product và seller bằng SCD Type 2.
- 87 dbt data tests được khai báo cho tính đầy đủ, duy nhất, quan hệ khóa và các quy tắc nghiệp vụ.
- Airflow DAG điều phối batch ELT và ghi pipeline telemetry vào `gold.pipeline_audit_logs`.
- Power BI gồm hai trang: Sales và Delivery SLA.
- Kiểm tra local đã ghi nhận: 8 Python unit tests pass; một lần `dbt build` chạy 109 resources với `PASS=109`, `WARN=0`, `ERROR=0`.

CI trên GitHub chạy compile Python, pytest và `dbt parse`. CI không kết nối database để chạy `dbt build` hoặc 87 data tests.

## Kiến trúc

```text
Olist source tables in meridian_source (PostgreSQL)
  -> simulate batch date for source transactions
  -> Python extract and reconciliation
  -> meridian_dwh.bronze (raw-like, batch-aware)
  -> dbt staging + intermediate in silver
  -> dbt SCD2 snapshots in silver
  -> dbt dimensions, facts and marts in gold
  -> Power BI Sales and Delivery SLA

Apache Airflow coordinates the batch; Docker runs Airflow and its metadata DB.
Pipeline telemetry is written to gold.pipeline_audit_logs.
```

PostgreSQL source và warehouse là hai database trên PostgreSQL host. PostgreSQL container trong Compose chỉ dùng lưu metadata của Airflow, không phải database warehouse.

## Cấu trúc repository

```text
Meridian-Retail-DWH/
├── .github/
│   └── workflows/
│       └── ci.yml                     # Compile Python, pytest, dbt parse
├── bi_dashboard/
│   ├── bi_dashboard.pbix              # Power BI report
│   ├── README.md                      # Tables, report pages and setup notes
│   └── screenshots/
│       ├── Sales.png
│       └── Delivery SLA.png
├── dags/
│   └── meridian_daily_elt_dag.py      # Seven-task daily ELT DAG
├── data/                              # Olist input CSVs used to seed source tables
│   ├── olist_customers_dataset.csv
│   ├── olist_geolocation_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_orders_dataset.csv
│   ├── olist_products_dataset.csv
│   ├── olist_sellers_dataset.csv
│   └── product_category_name_translation.csv
├── dbt_project/
│   ├── analyses/
│   ├── macros/
│   │   ├── audit_row_count.sql
│   │   └── generate_schema_name.sql
│   ├── models/
│   │   ├── staging/                   # 9 stg_* source-cleanup models
│   │   ├── intermediate/              # 2 grain-specific enrichment models
│   │   └── marts/                     # 4 dimensions, 2 facts, 2 marts
│   ├── snapshots/                     # Customer, product, seller SCD2
│   ├── tests/                         # 6 custom SQL assertions
│   ├── seeds/
│   ├── dbt_project.yml                # Model schema routing
│   ├── profiles.yml                   # PostgreSQL target from environment
│   └── packages.yml
├── docker/
│   └── airflow/
│       ├── Dockerfile
│       └── requirements.txt
├── docs/
│   ├── csv/                           # Exported pipeline audit evidence
│   └── screenshots/                   # Airflow and audit evidence
├── scripts/
│   ├── db.py                           # Source/DWH SQLAlchemy engines
│   ├── simulate_daily_orders.py        # Assign source rows to daily batches
│   ├── extract_to_bronze.py            # Extract static and batch tables
│   ├── reconciliation.py                # Compare source/Bronze row counts
│   ├── log_pipeline_metrics.py         # Write pipeline audit records
│   ├── seed_initial_data.py             # Reference stub; not a CSV loader
│   └── cleanup_silver_legacy.py         # Remove old dim/fact/mart tables in Silver
├── sql_init/
│   ├── 01_init_databases.sql
│   ├── 02_create_source_tables.sql
│   ├── 03_create_dwh_schemas.sql
│   ├── 04_create_audit_tables.sql
│   └── 05_create_bronze_tables.sql
├── tests/
│   └── test_scaffold.py                 # Python unit tests
├── .env.example                         # Safe local configuration template
├── .gitignore
├── .vscode/
│   └── settings.json                    # Workspace Python environment settings
├── docker-compose.yml                   # Airflow services and metadata DB
├── Makefile                             # Common local commands
├── pyproject.toml                       # Python project and pytest config
└── README.md
```

`.env` is intentionally excluded from Git. Airflow logs, Python caches, pytest cache and dbt `target/`/`logs/`/`dbt_packages/` are generated at runtime and remain ignored; the source CSVs and workspace settings shown above are included.

## Data flow và grain

1. **Source:** `meridian_source.public` chứa customers, sellers, products, category translation, orders, order items, payments, reviews và geolocation. Giao dịch được gán `source_batch_date` theo `order_purchase_timestamp`; các bảng liên quan nhận cùng ngày batch.
2. **Bronze:** Python đọc source theo batch, nạp vào `meridian_dwh.bronze` và gắn `_batch_id`, `_ingested_at`, `_source_table` cùng metadata nguồn. Các bảng tham chiếu tĩnh có thể được nạp lại bằng `--include-static`.
3. **Silver staging:** 9 `stg_*` models chuẩn hóa chuỗi rỗng/khoảng trắng, trạng thái, timestamp và bổ sung bản dịch category; giữ metadata batch để truy vết.
4. **Silver intermediate:** `int_orders_enriched` tạo grain một dòng mỗi order, tổng hợp item/payment/review metrics trước khi join; `int_order_items_enriched` giữ grain một dòng mỗi order item và thêm thuộc tính order/product/seller.
5. **Snapshots:** ba snapshot dùng strategy `check`. Customer theo dõi zip code/city/state; product theo dõi category và thuộc tính kích thước/mô tả; seller theo dõi zip code/city/state. Bản ghi được quản lý theo thời hạn SCD2.
6. **Gold:** 4 dimensions, 2 facts và 2 marts phục vụ phân tích. `fct_orders` có grain order; `fct_order_items` có grain order item; `mart_delivery_sla` phân loại SLA theo order; `mart_sales_performance` tổng hợp theo tháng, category và seller.
7. **Observability:** reconciliation so sánh row counts giữa source và Bronze cho orders, order items, payments và reviews; pipeline metrics được lưu trong `gold.pipeline_audit_logs`.

Schema routing: staging/intermediate và snapshots ở `silver`; dimensions, facts và marts ở `gold`. Schema `snapshots` có thể tồn tại rỗng từ lần cấu hình cũ, không phải nơi dbt hiện lưu snapshot.

## Airflow orchestration

DAG `meridian_daily_elt` chạy theo thứ tự:

```text
simulate_batch
  -> extract_bronze
  -> reconcile_bronze
  -> build_silver
  -> snapshot_dimensions
  -> build_gold
  -> log_pipeline_success
```

DAG có lịch `50 22 * * *` theo UTC, `catchup=False`, tối đa một active run và retry hai lần, cách nhau năm phút. Có thể truyền `batch_date` khi trigger thủ công để chạy ngày mong muốn. Task mô phỏng chỉ gán batch metadata cho các source rows có sẵn; nó không thay thế bước nạp ban đầu Olist vào source.

## Cấu hình môi trường local

### Yêu cầu

- Python 3.11 trở lên.
- PostgreSQL chạy trên host với quyền tạo database/schema và hai database `meridian_source`, `meridian_dwh`.
- Docker Desktop/Compose nếu muốn chạy Airflow.
- Power BI Desktop nếu muốn mở hoặc refresh report.
- Olist CSV đầu vào đã được lưu trong `data/`; cần nạp chúng vào source tables trước khi chạy pipeline.

### 1. Cấu hình secrets local

Sao chép `.env.example` thành `.env` rồi điền cấu hình PostgreSQL local. Không commit `.env` và không đưa password vào README, screenshot hoặc log. Với script/dbt chạy trực tiếp trên Windows, đặt `POSTGRES_HOST=localhost`. Docker Compose tự dùng `host.docker.internal` để container truy cập PostgreSQL trên host.

### 2. Khởi tạo database và schema

Chạy một lần các SQL init theo đúng database đích. Lệnh đầu tạo hai database nên chỉ chạy khi chúng chưa tồn tại:

```powershell
psql -h localhost -U postgres -d postgres -f sql_init/01_init_databases.sql
psql -h localhost -U postgres -d meridian_source -f sql_init/02_create_source_tables.sql
psql -h localhost -U postgres -d meridian_dwh -f sql_init/03_create_dwh_schemas.sql
psql -h localhost -U postgres -d meridian_dwh -f sql_init/04_create_audit_tables.sql
psql -h localhost -U postgres -d meridian_dwh -f sql_init/05_create_bronze_tables.sql
```

Các file SQL tạo database/schema/table, **không tự nạp CSV vào PostgreSQL**. CSV đầu vào đã có trong `data/`, nhưng `scripts/seed_initial_data.py` hiện là reference stub, không phải loader Olist hoàn chỉnh. Cần import dữ liệu vào các source tables theo DDL ở `02_create_source_tables.sql` và bảo đảm giao dịch có `source_batch_date`, `source_loaded_at`. Nếu không có source rows, extraction/reconciliation không tạo ra dữ liệu phân tích.

### 3. Cài Python dependencies

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r docker/airflow/requirements.txt
python -m pip install pytest
```

`make setup` cũng cài các dependencies trong virtual environment.

### 4. Kiểm tra Python và dbt

```powershell
python -m compileall -q scripts dags tests
python -m pytest tests -q
dbt parse --project-dir dbt_project --profiles-dir dbt_project
```

Khi source và DWH đã có dữ liệu, chạy dbt build:

```powershell
dbt build --project-dir dbt_project --profiles-dir dbt_project
```

`dbt build` cần kết nối được PostgreSQL và đọc được Bronze sources. `make dbt-build`, `make dbt-test` và `make dbt-snapshot` là các target tương ứng trong Makefile.

### 5. Chạy Airflow bằng Docker

Tạo `.env` trước vì Compose mount file này vào container. Build image tùy chỉnh rồi mới bật services:

```powershell
docker build -t meridian-airflow:local docker/airflow
docker compose up -d
docker compose ps
```

Mở `http://localhost:8080`. Tài khoản local mặc định trong Compose là `admin` / `admin`; chỉ dùng trong môi trường local, không expose service ra mạng hoặc dùng cấu hình này cho production. Tắt services bằng `docker compose stop`; tránh `docker compose down -v` vì `-v` xóa volume metadata.

### 6. Mở Power BI

Mở [`bi_dashboard/bi_dashboard.pbix`](bi_dashboard/bi_dashboard.pbix), kết nối PostgreSQL `localhost:5432`, database `meridian_dwh`, chọn Import và dùng các bảng Gold: `dim_customers`, `dim_date`, `dim_products`, `dim_sellers`, `fct_orders`, `fct_order_items`, `mart_sales_performance`, `mart_delivery_sla`. Report gồm hai trang Sales và Delivery SLA; ảnh nằm trong `bi_dashboard/screenshots/`.

## Kiểm thử và CI

- Python unit tests: `python -m pytest tests -q` (hiện có 8 tests).
- dbt: 19 models, 3 snapshots, 87 data tests. Một lần build đã ghi nhận 109 resources pass tổng cộng; 109 là tổng model/snapshot/test chạy, không phải 109 test.
- GitHub Actions chạy trên push và pull request: Python compile, pytest và `dbt parse`.
- CI hiện không có PostgreSQL service và không chạy `dbt build`; các dbt data tests cần được chạy local trên database có dữ liệu.

## Xem pipeline audit

Audit table là `meridian_dwh.gold.pipeline_audit_logs`. Ví dụ truy vấn lần chạy gần nhất:

```sql
SELECT
    dag_run_id,
    task_id,
    batch_id,
    dq_test_status,
    pipeline_status,
    duration_seconds,
    created_at
FROM gold.pipeline_audit_logs
ORDER BY created_at DESC
LIMIT 20;
```

## Troubleshooting

- **Database connection refused/authentication failed:** kiểm tra PostgreSQL service, port, user/password trong `.env`; host scripts chạy trực tiếp dùng `localhost`, container dùng `host.docker.internal`.
- **dbt báo không tìm thấy source/table:** kiểm tra đã chạy đủ SQL init và đã nạp dữ liệu vào các source tables, sau đó chạy Bronze extraction.
- **Compose báo không có image `meridian-airflow:local`:** build image bằng `docker build -t meridian-airflow:local docker/airflow` trước `docker compose up -d`.
- **Schema `gold` thiếu bảng:** chạy `dbt build` thành công rồi refresh metadata trong DBeaver; models trong `marts` được route vào `gold`.
- **Chạy batch không có dòng:** source cần có orders với `order_purchase_timestamp` trong ngày batch được chọn; task mô phỏng không tự tạo giao dịch mới.

## Bảo mật và dữ liệu

- `.env` chứa credentials local và được `.gitignore` loại khỏi Git; chỉ commit `.env.example` với giá trị mẫu.
- Các CSV Olist trong `data/` được commit cùng project; credentials và `.env` thì không.
- Airflow local credentials trong Compose chỉ dành cho máy cá nhân. Không dùng default secret/password khi triển khai môi trường chia sẻ hoặc production.

## Power BI

- File dashboard: [`bi_dashboard/bi_dashboard.pbix`](bi_dashboard/bi_dashboard.pbix).
- Ảnh trang Sales và Delivery SLA: `bi_dashboard/screenshots/`.
- Kết nối Power BI Desktop tới PostgreSQL `localhost:5432`, database `meridian_dwh`, rồi import các bảng Gold.

## Quy tắc repository

- Không lưu password thật, secret hoặc dữ liệu CSV nguồn trong Git.
- Cấu hình local được giữ trong `.env`, còn `.env.example` chỉ chứa tên biến và giá trị mẫu.
- Chạy test Python trước khi gửi thay đổi và chạy dbt build trước khi xuất bản dữ liệu Gold.
- Bằng chứng vận hành được lưu trong `docs/screenshots/`.