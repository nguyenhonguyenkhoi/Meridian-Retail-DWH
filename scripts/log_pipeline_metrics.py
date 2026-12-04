"""TODO: Thu thập metric pipeline/dbt và ghi vào gold.pipeline_audit_logs.

Nhiệm vụ:
- Ghi dag_run_id, task_id và batch_id.
- Ghi số dòng inserted, updated, deleted và rejected.
- Ghi duration, test status, pipeline status và failure step.
- Luôn chạy ở nhánh all_done của Airflow.
"""
