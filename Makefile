.PHONY: help setup dbt-build dbt-test dbt-snapshot dbt-full airflow-up airflow-down python-test audit

help:
	@echo "Meridian Retail DWH commands"
	@echo "  make setup          - Create venv and install Python/dbt dependencies"
	@echo "  make python-test    - Run Python unit tests"
	@echo "  make dbt-build      - Build and test dbt models"
	@echo "  make dbt-snapshot   - Run customer, product and seller snapshots"
	@echo "  make airflow-up     - Start Docker Compose Airflow stack"
	@echo "  make airflow-down   - Stop Docker Compose Airflow stack"

setup:
	python -m venv .venv
	.venv/Scripts/python -m pip install --upgrade pip
	.venv/Scripts/python -m pip install -r docker/airflow/requirements.txt
	.venv/Scripts/python -m pip install pytest

python-test:
	python -m pytest tests -q

dbt-build:
	dbt build --project-dir dbt_project --profiles-dir dbt_project

dbt-test:
	dbt test --project-dir dbt_project --profiles-dir dbt_project

dbt-snapshot:
	dbt snapshot --project-dir dbt_project --profiles-dir dbt_project

airflow-up:
	docker compose up -d

airflow-down:
	docker compose down

audit:
	python scripts/reconciliation.py --start-date 2018-10-01 --end-date 2018-10-17 --log-audit
