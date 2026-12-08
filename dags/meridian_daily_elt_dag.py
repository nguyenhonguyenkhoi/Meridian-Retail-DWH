from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator


PROJECT_ROOT = "/opt/airflow"

default_args = {
    "owner": "meridian_retail",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="meridian_daily_elt",
    description="Meridian Retail ELT pipeline",
    default_args=default_args,
    start_date=datetime(2018, 10, 1),
    schedule="50 22 * * *",
    catchup=False,
    max_active_runs=1,
    params={"batch_date": ""},
    tags=["meridian", "elt", "dbt", "postgresql"],
) as dag:

    simulate_batch = BashOperator(
        task_id="simulate_batch",
        bash_command=(
            "cd {{ params.project_root }}/scripts && "
            "python simulate_daily_orders.py "
            "--start-date {{ params.batch_date or ds }} --end-date {{ params.batch_date or ds }}"
        ),
        params={"project_root": PROJECT_ROOT},
    )

    extract_bronze = BashOperator(
        task_id="extract_bronze",
        bash_command=(
            "cd {{ params.project_root }}/scripts && "
            "python extract_to_bronze.py "
            "--start-date {{ params.batch_date or ds }} --end-date {{ params.batch_date or ds }} --include-static"
        ),
        params={"project_root": PROJECT_ROOT},
    )

    reconcile_bronze = BashOperator(
        task_id="reconcile_bronze",
        bash_command=(
            "cd {{ params.project_root }}/scripts && "
            "python reconciliation.py "
            "--start-date {{ params.batch_date or ds }} --end-date {{ params.batch_date or ds }} --log-audit"
        ),
        params={"project_root": PROJECT_ROOT},
    )

    build_silver = BashOperator(
        task_id="build_silver",
        bash_command=(
            "cd {{ params.project_root }}/dbt_project && "
            "dbt build --select path:models/staging path:models/intermediate "
            "--profiles-dir . --project-dir ."
        ),
        params={"project_root": PROJECT_ROOT},
    )

    snapshot_dimensions = BashOperator(
        task_id="snapshot_dimensions",
        bash_command=(
            "cd {{ params.project_root }}/dbt_project && "
            "dbt snapshot --select snapshot_customers "
            "snapshot_products snapshot_sellers "
            "--profiles-dir . --project-dir ."
        ),
        params={"project_root": PROJECT_ROOT},
    )

    build_gold = BashOperator(
        task_id="build_gold",
        bash_command=(
            "cd {{ params.project_root }}/dbt_project && "
            "dbt build --select dim_customers dim_sellers dim_products "
            "fct_orders fct_order_items "
            "mart_sales_performance mart_delivery_sla "
            "--profiles-dir . --project-dir ."
        ),
        params={"project_root": PROJECT_ROOT},
    )

    log_success = BashOperator(
        task_id="log_pipeline_success",
        bash_command=(
            "cd {{ params.project_root }}/scripts && "
            "python log_pipeline_metrics.py "
            "--dag-run-id {{ run_id }} "
            "--task-id pipeline_success "
            "--batch-id orders_{{ params.batch_date or ds }} "
            "--dq-status PASSED "
            "--pipeline-status SUCCEEDED"
        ),
        params={"project_root": PROJECT_ROOT},
        trigger_rule="all_success",
    )

    (
        simulate_batch
        >> extract_bronze
        >> reconcile_bronze
        >> build_silver
        >> snapshot_dimensions
        >> build_gold
        >> log_success
    )