# Dashboard Power BI

## Kết nối PostgreSQL

1. Mở Power BI Desktop.
2. Chọn `Get Data` -> `PostgreSQL database`.
3. Server: `localhost:5432` hoặc địa chỉ PostgreSQL host tương ứng.
4. Database: `meridian_dwh`.
5. Chọn Data Connectivity Mode `Import`.
6. Import các bảng Gold cần thiết:
   - `gold.dim_customers`
   - `gold.dim_date`
   - `gold.dim_products`
   - `gold.dim_sellers`
   - `gold.fct_orders`
   - `gold.fct_order_items`
   - `gold.mart_sales_performance`
   - `gold.mart_delivery_sla`

## Trang Sales

- KPI: tổng doanh thu và tổng số đơn hàng.
- Đường xu hướng doanh thu theo tháng.
- Doanh thu theo danh mục sản phẩm.
- Top 10 seller theo doanh thu.
- Slicer: năm, seller state và danh mục sản phẩm.

## Trang Delivery SLA

- KPI: số ngày giao trung bình.
- Donut phân bổ đơn hàng theo `delivery_status`.
- Thời gian giao trung bình theo `customer_state`.
- Slicer: tháng/năm và bang khách hàng.

## Trạng thái triển khai

Dashboard đã hoàn thiện và được lưu tại [`bi_dashboard.pbix`](bi_dashboard.pbix). Ảnh chụp hai trang nằm trong `screenshots/`.
