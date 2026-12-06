import argparse
from datetime import datetime, timezone

from sqlalchemy import text
from sqlalchemy.engine import Engine

from db import get_dwh_engine

VALID_DQ_STATUSES = [
    "PASSED",
    "FAILED",
    "SKIPPED",
    "NOT_RUN",
]

VALID_PIPELINE_STATUSES = [
    "SUCCEEDED",
    "FAILED",
    "RETRIED",
    "DATA_QUALITY_BLOCKED",
]

def parse_datetime(value: str) -> datetime:
    try:
        parsed = datetime.fromisoformat(value)
        
        if parsed.tzinfo is None:
            parsed = parsed.replace(tzinfo=timezone.utc)
        return parsed
    except ValueError as exc:
        raise argparse.ArgumentTypeError(
            "Timestamp đang lỗi định dạng, phải theo chuẩn dạng ISO 8601."
        ) from exc
        
def log_pipeline_metrics(
    dwh_engine: Engine,
    metrics: dict,
) -> int:
    sql = text("""
        INSERT INTO gold.pipeline_audit_logs (
            dag_run_id,
            task_id,
            batch_id,
            batch_started_at,
            batch_finished_at,
            duration_seconds,
            rows_extracted,
            rows_inserted,
            rows_updated,
            rows_deleted,
            rows_rejected,
            rows_loaded_gold,
            dq_test_status,
            pipeline_status,
            failure_step,
            error_message
        )
        VALUES (
            :dag_run_id,
            :task_id,
            :batch_id,
            :batch_started_at,
            :batch_finished_at,
            :duration_seconds,
            :rows_extracted,
            :rows_inserted,
            :rows_updated,
            :rows_deleted,
            :rows_rejected,
            :rows_loaded_gold,
            :dq_test_status,
            :pipeline_status,
            :failure_step,
            :error_message
        )
        RETURNING log_id
            """)
    with dwh_engine.begin() as conn:
        result = conn.execute(sql, metrics)
        return int(result.scalar_one())
    
def main() -> None:
    parser = argparse.ArgumentParser(
        description="Ghi pipeline metrics vào audit log."
    )
    parser.add_argument(
        "--dag-run-id",
        help="ID lần chạy Airflow.",
    )
    parser.add_argument(
        "--task-id",
        help="Tên task Airflow.",
    )
    parser.add_argument(
        "--batch-id",
        required=True,
        help="Ví dụ: orders_2018-08-05.",
    )
    parser.add_argument(
        "--started-at",
        type=parse_datetime,
        help="Timestamp ISO 8601.",
    )
    parser.add_argument(
        "--rows-extracted",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--rows-inserted",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--rows-updated",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--rows-deleted",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--rows-rejected",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--rows-loaded-gold",
        type=int,
        default=0,
    )
    parser.add_argument(
        "--dq-status",
        choices=VALID_DQ_STATUSES,
        default="NOT_RUN",
    )
    parser.add_argument(
        "--pipeline-status",
        choices=VALID_PIPELINE_STATUSES,
        required=True,
    )
    parser.add_argument("--failure-step")
    parser.add_argument("--error-message")
    args = parser.parse_args()

    started_at = args.started_at or datetime.now(timezone.utc)
    finished_at = datetime.now(timezone.utc)
    duration_seconds = (
        finished_at - started_at
    ).total_seconds()

    metrics = {
        "dag_run_id": args.dag_run_id,
        "task_id": args.task_id,
        "batch_id": args.batch_id,
        "batch_started_at": started_at,
        "batch_finished_at": finished_at,
        "duration_seconds": duration_seconds,
        "rows_extracted": args.rows_extracted,
        "rows_inserted": args.rows_inserted,
        "rows_updated": args.rows_updated,
        "rows_deleted": args.rows_deleted,
        "rows_rejected": args.rows_rejected,
        "rows_loaded_gold": args.rows_loaded_gold,
        "dq_test_status": args.dq_status,
        "pipeline_status": args.pipeline_status,
        "failure_step": args.failure_step,
        "error_message": args.error_message,
    }

    dwh_engine = get_dwh_engine()

    try:
        log_id = log_pipeline_metrics(dwh_engine, metrics)
        print(f"Đã ghi pipeline audit log: log_id={log_id}")
    finally:
        dwh_engine.dispose()

if __name__ == "__main__":
    main()