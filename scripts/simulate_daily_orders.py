import argparse
from datetime import date, datetime, time, timedelta

from sqlalchemy import text
from sqlalchemy.engine import Engine

from db import get_source_engine


def parse_date(value: str) -> date:
    try:
        return date.fromisoformat(value)
    except ValueError as exc:
        raise argparse.ArgumentTypeError(
            "Ngày phải theo định dạng YYYY-MM-DD."
        ) from exc


def simulate_batch(engine: Engine, batch_date: date) -> dict[str, int]:
    batch_start = datetime.combine(batch_date, time.min)
    batch_end = batch_start + timedelta(days=1)

    params = {
        "batch_date": batch_date,
        "batch_start": batch_start,
        "batch_end": batch_end,
    }

    update_orders = text("""
        UPDATE public.orders
        SET
            source_batch_date = :batch_date,
            source_loaded_at = COALESCE(source_loaded_at, NOW())
        WHERE order_purchase_timestamp >= :batch_start
          AND order_purchase_timestamp < :batch_end
    """)

    update_related_tables = {
        "order_items": text("""
            UPDATE public.order_items
            SET
                source_batch_date = :batch_date,
                source_loaded_at = COALESCE(source_loaded_at, NOW())
            WHERE order_id IN (
                SELECT order_id
                FROM public.orders
                WHERE order_purchase_timestamp >= :batch_start
                  AND order_purchase_timestamp < :batch_end
            )
        """),
        "order_payments": text("""
            UPDATE public.order_payments
            SET
                source_batch_date = :batch_date,
                source_loaded_at = COALESCE(source_loaded_at, NOW())
            WHERE order_id IN (
                SELECT order_id
                FROM public.orders
                WHERE order_purchase_timestamp >= :batch_start
                  AND order_purchase_timestamp < :batch_end
            )
        """),
        "order_reviews": text("""
            UPDATE public.order_reviews
            SET
                source_batch_date = :batch_date,
                source_loaded_at = COALESCE(source_loaded_at, NOW())
            WHERE order_id IN (
                SELECT order_id
                FROM public.orders
                WHERE order_purchase_timestamp >= :batch_start
                  AND order_purchase_timestamp < :batch_end
            )
        """),
    }

    with engine.begin() as connection:
        counts = {
            "orders": connection.execute(update_orders, params).rowcount or 0
        }

        for table_name, statement in update_related_tables.items():
            counts[table_name] = (
                connection.execute(statement, params).rowcount or 0
            )

    return counts


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Đánh dấu batch đơn hàng theo ngày trong meridian_source."
    )
    parser.add_argument(
        "--start-date",
        type=parse_date,
        required=True,
        help="Ngày đầu tiên, định dạng YYYY-MM-DD.",
    )
    parser.add_argument(
        "--end-date",
        type=parse_date,
        help="Ngày cuối cùng, tính cả ngày này. Mặc định bằng start-date.",
    )
    args = parser.parse_args()

    end_date = args.end_date or args.start_date
    if end_date < args.start_date:
        parser.error("--end-date không được trước --start-date.")

    engine = get_source_engine()

    try:
        batch_date = args.start_date
        while batch_date <= end_date:
            counts = simulate_batch(engine, batch_date)
            batch_id = f"orders_{batch_date.isoformat()}"

            print(
                f"Batch {batch_id}: "
                f"orders={counts['orders']}, "
                f"order_items={counts['order_items']}, "
                f"order_payments={counts['order_payments']}, "
                f"order_reviews={counts['order_reviews']}"
            )

            batch_date += timedelta(days=1)
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
