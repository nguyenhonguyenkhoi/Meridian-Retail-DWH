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

- KPI: total gross revenue, order count, item count, average item price.
- Đường xu hướng revenue theo `year_month`.
- Product category và seller state làm drill-down.
- Bảng top seller và top category theo gross revenue.
- Slicer: year, quarter, month, category, seller state.

## Trang Delivery SLA

- KPI: delivered orders, on-time rate, average delivery days, late orders.
- Phân bố `delivery_status` và `delivery_variance_days`.
- Delivery days theo customer state và month.
- Chi tiết từng order với estimated/delivered date.
- Slicer: year, month, order status, delivery status, customer state.

## Trạng thái triển khai

Power BI Desktop chưa được cài trong môi trường hiện tại nên file `.pbix` và ảnh dashboard cần hoàn thiện trên máy Windows có Power BI Desktop.

Sau khi hoàn thiện, lưu file `meridian_retail_analytics.pbix` vào thư mục này và thêm ảnh dashboard vào `bi_dashboard/screenshots/`.
