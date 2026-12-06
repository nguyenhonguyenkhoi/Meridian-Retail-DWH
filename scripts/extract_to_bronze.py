import argparse
from datetime import date, timedelta
from typing import Iterable

from sqlalchemy import text
from sqlalchemy.engine import Engine

from db import get_dwh_engine, get_source_engine


TABLE_COLUMNS = {
    "customers": [
        "customer_id",
        "customer_unique_id",
        "customer_zip_code_prefix",
        "customer_city",
        "customer_state",
    ],
    "sellers": [
        "seller_id",
        "seller_zip_code_prefix",
        "seller_city",
        "seller_state",
    ],
    "products": [
        "product_id",
        "product_category_name",
        "product_name_lenght",
        "product_description_lenght",
        "product_photos_qty",
        "product_weight_g",
        "product_length_cm",
        "product_height_cm",
        "product_width_cm",
    ],
    "category_translation": [
        "product_category_name",
        "product_category_name_english",
    ],
    "orders": [
        "order_id",
        "customer_id",
        "order_status",
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "order_items": [
        "order_id",
        "order_item_id",
        "product_id",
        "seller_id",
        "shipping_limit_date",
        "price",
        "freight_value",
    ],
    "order_payments": [
        "order_id",
        "payment_sequential",
        "payment_type",
        "payment_installments",
        "payment_value",
    ],
    "order_reviews": [
        "review_id",
        "order_id",
        "review_score",
        "review_comment_title",
        "review_comment_message",
        "review_creation_date",
        "review_answer_timestamp",
    ],
    "geolocation": [
        "geolocation_zip_code_prefix",
        "geolocation_lat",
        "geolocation_lng",
        "geolocation_city",
        "geolocation_state",
    ],
}

TRANSACTION_TABLES = [
    "orders",
    "order_items",
    "order_payments",
    "order_reviews",
]

STATIC_TABLES = [
    "customers",
    "sellers",
    "products",
    "category_translation",
    "geolocation",
]

def parse_date(value: str) -> date:
    try:
        return date.fromisoformat(value)
    except ValueError as exc:
        raise argparse.ArgumentTypeError(
            "Sai định dạng rồi, ngày phải theo dạng YYYY-MM-DD."
        ) from exc
        
def read_source_rows(
    source_engine: Engine,
    table_name: str,
    batch_date: date
) -> list[dict]:
    columns = TABLE_COLUMNS[table_name]
    
    select_columns = ", ".join(columns + [
        "source_loaded_at",
        "source_batch_date",
    ])

    statement = text(f"""
        SELECT {select_columns}
        FROM public.{table_name}
        {"WHERE source_batch_date = :batch_date" if table_name in TRANSACTION_TABLES else ""}
    """)

    params = {"batch_date": batch_date}

    with source_engine.connect() as connection:
        result = connection.execute(statement, params)
        return [dict(row) for row in result.mappings()]
    
def extract_table(
    source_engine: Engine,
    dwh_engine: Engine,
    table_name: str,
    batch_date: date,
    batch_id: str | None = None,
) -> int:
    batch_id = batch_id or f"orders_{batch_date.isoformat()}"
    rows = read_source_rows(source_engine, table_name, batch_date)

    if not rows:
        return 0
    
    for row in rows:
        row["source_loaded_at"] = row.get("source_loaded_at")
        row["source_batch_date"] = batch_date
        row["_batch_id"] = batch_id
        row["_source_table"] = table_name
        
    insert_columns = TABLE_COLUMNS[table_name] + [
        "source_loaded_at",
        "source_batch_date",
        "_batch_id",
        "_source_table",
    ]
    
    insert_statement = text(f"""
        INSERT INTO bronze.{table_name}
            ({", ".join(insert_columns)})
        VALUES
            ({", ".join(f":{column}" for column in insert_columns)})
    """)

    if table_name in STATIC_TABLES:
        delete_statement = text("""
            DELETE FROM bronze.{table_name}
        """.format(table_name=table_name))
        delete_params = {}
    else:
        delete_statement = text("""
            DELETE FROM bronze.{table_name}
            WHERE _batch_id = :batch_id
        """.format(table_name=table_name))
        delete_params = {"batch_id": batch_id}

    watermark_statement = text("""
        UPDATE bronze.etl_watermarks
        SET
            last_successful_batch_date = :batch_date,
            last_successful_batch_id = :batch_id,
            last_successful_at = NOW(),
            updated_at = NOW()
        WHERE source_table = :table_name
    """)

    with dwh_engine.begin() as connection:
        connection.execute(delete_statement, delete_params)

        connection.execute(insert_statement, rows)

        connection.execute(
            watermark_statement,
            {
                "batch_date": batch_date,
                "batch_id": batch_id,
                "table_name": table_name,
            },
        )

    return len(rows)

def extract_static_tables(
    source_engine: Engine,
    dwh_engine: Engine,
    batch_date: date,
) -> dict[str, int]:
    counts = {}

    for table_name in STATIC_TABLES:
        counts[table_name] = extract_table(
            source_engine,
            dwh_engine,
            table_name,
            batch_date,
            batch_id="static_reference",
        )

    return counts


def extract_batch(
    source_engine: Engine,
    dwh_engine: Engine,
    batch_date: date,
) -> dict[str, int]:
    counts = {}

    for table_name in TRANSACTION_TABLES:
        counts[table_name] = extract_table(
            source_engine,
            dwh_engine,
            table_name,
            batch_date,
        )

    return counts

def iterate_dates(start_date: date, end_date: date) -> Iterable[date]:
    current_date = start_date

    while current_date <= end_date:
        yield current_date
        current_date += timedelta(days=1)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Extract dữ liệu source đã đánh dấu batch vào Bronze."
    )
    parser.add_argument(
        "--start-date",
        type=parse_date,
        required=True,
        help="Ngày batch đầu tiên, định dạng YYYY-MM-DD.",
    )
    parser.add_argument(
        "--end-date",
        type=parse_date,
        help="Ngày batch cuối, tính cả ngày này.",
    )
    parser.add_argument(
        "--include-static",
        action="store_true",
        help="Có nạp thêm 5 bảng tham chiếu vào Bronze.",
    )
    args = parser.parse_args()

    end_date = args.end_date or args.start_date

    if end_date < args.start_date:
        parser.error("--end-date không được trước --start-date.")

    source_engine = get_source_engine()
    dwh_engine = get_dwh_engine()

    try:
        if args.include_static:
            static_counts = extract_static_tables(
                source_engine,
                dwh_engine,
                args.start_date,
            )
            print(
                "Static snapshot: "
                + ", ".join(
                    f"{table_name}={row_count}"
                    for table_name, row_count in static_counts.items()
                )
            )

        for batch_date in iterate_dates(args.start_date, end_date):
            counts = extract_batch(
                source_engine,
                dwh_engine,
                batch_date,
            )

            batch_id = f"orders_{batch_date.isoformat()}"
            print(
                f"Batch {batch_id}: "
                + ", ".join(
                    f"{table_name}={row_count}"
                    for table_name, row_count in counts.items()
                )
            )
    except KeyboardInterrupt:
        print("\nĐã hủy static/batch extract. Transaction hiện tại đã rollback.")
        raise SystemExit(130)
    finally:
        source_engine.dispose()
        dwh_engine.dispose()


if __name__ == "__main__":
    main()