import argparse
from datetime import date, datetime, timedelta, timezone
from typing import Iterable

from sqlalchemy import text
from sqlalchemy.engine import Engine

from db import get_dwh_engine, get_source_engine
from log_pipeline_metrics import log_pipeline_metrics

TRANSACTION_TABLES = [
    "orders",
    "order_items",
    "order_payments",
    "order_reviews",
]

def parse_date(value: str) -> date:
    try:
        return date.fromisoformat(value)
    except ValueError as exc:
        raise argparse.ArgumentTypeError(
        "Ngày phải theo định dạng YYYY-MM-DD."
        ) from exc

def count_source_rows(
    source_engine: Engine,
    table_name: str,
    batch_date: date,
) -> int:
    sql = text(f"""
            SELECT COUNT(*)
            FROM public.{table_name}
            WHERE source_batch_date = :batch_date
        """)
    with source_engine.connect() as conn:
        result = conn.execute(sql, {"batch_date": batch_date},)
        return int(result.scalar_one())
    
def count_bronze_rows(
    dwh_engine: Engine,
    table_name: str,
    batch_id: str,
) -> int:
    sql = text(f"""
            SELECT COUNT(*)
            FROM bronze.{table_name}
            WHERE _batch_id = :batch_id
        """)
    with dwh_engine.connect() as conn:
        result = conn.execute(sql, {"batch_id": batch_id},)
        return int(result.scalar_one())
    
def reconcile_batch(
    source_engine: Engine,
    dwh_engine: Engine,
    batch_date: date,
) -> dict[str, dict[str, int | bool]]:
    batch_id = f"orders_{batch_date.isoformat()}"
    results = {}
    
    print(f"\nBatch: {batch_id}")
    
    for table_name in TRANSACTION_TABLES:
        source_count = count_source_rows(
                    source_engine,
                    table_name,
                    batch_date,)
        
        bronze_count = count_bronze_rows(
                    dwh_engine,
                    table_name,
                    batch_id,)
        
        passed = source_count == bronze_count
        
        results[table_name] = {
            "source_count": source_count,
            "bronze_count": bronze_count,
            "passed": passed,
        }
        
        status = "PASSED" if passed else "FAILED"
        print(
            f"{table_name}: "
            f"source={source_count}, "
            f"bronze={bronze_count}, "
            f"{status}"
        )

    return results


def iterate_dates(
    start_date: date,
    end_date: date,
) -> Iterable[date]:
    current_date = start_date

    while current_date <= end_date:
        yield current_date
        current_date += timedelta(days=1)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Đối chiếu dữ liệu source với Bronze theo batch."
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
        "--log-audit",
        action="store_true",
        help="Ghi kết quả reconciliation vào gold.pipeline_audit_logs.",
    )
    args = parser.parse_args()

    end_date = args.end_date or args.start_date

    if end_date < args.start_date:
        parser.error("--end-date không được trước --start-date.")

    source_engine = get_source_engine()
    dwh_engine = get_dwh_engine()
    overall_passed = True

    try:
        for batch_date in iterate_dates(args.start_date, end_date):
            started_at = datetime.now(timezone.utc)

            results = reconcile_batch(
                source_engine,
                dwh_engine,
                batch_date,
            )

            batch_passed = all(
                result["passed"]
                for result in results.values()
            )
            overall_passed = overall_passed and batch_passed

            if args.log_audit:
                finished_at = datetime.now(timezone.utc)
                rows_extracted = sum(
                    int(result["source_count"])
                    for result in results.values()
                )
                rows_inserted = sum(
                    int(result["bronze_count"])
                    for result in results.values()
                )
                metrics = {
                    "dag_run_id": None,
                    "task_id": "reconciliation",
                    "batch_id": f"orders_{batch_date.isoformat()}",
                    "batch_started_at": started_at,
                    "batch_finished_at": finished_at,
                    "duration_seconds": (finished_at - started_at).total_seconds(),
                    "rows_extracted": rows_extracted,
                    "rows_inserted": rows_inserted,
                    "rows_updated": 0,
                    "rows_deleted": 0,
                    "rows_rejected": 0,
                    "rows_loaded_gold": 0,
                    "dq_test_status": "PASSED" if batch_passed else "FAILED",
                    "pipeline_status": "SUCCEEDED" if batch_passed else "DATA_QUALITY_BLOCKED",
                    "failure_step": None if batch_passed else "reconciliation",
                    "error_message": None if batch_passed else "Source và Bronze có số dòng không khớp.",
                }
                log_pipeline_metrics(dwh_engine, metrics)

        print("\nOverall: " + ("PASS" if overall_passed else "FAIL"))

        if not overall_passed:
            raise SystemExit(1)
    finally:
        source_engine.dispose()
        dwh_engine.dispose()


if __name__ == "__main__":
    main()