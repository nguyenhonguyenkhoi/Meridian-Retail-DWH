import argparse
from datetime import date

import pytest

import reconciliation
import simulate_daily_orders
import extract_to_bronze
import db


def test_parse_date_accepts_iso_format():
    assert reconciliation.parse_date("2026-12-08") == date(2026, 12, 8)


def test_parse_date_rejects_invalid_format():
    with pytest.raises(argparse.ArgumentTypeError):
        reconciliation.parse_date("08/12/2026")


def test_iterate_dates_is_inclusive():
    dates = list(reconciliation.iterate_dates(
        date(2026, 12, 8),
        date(2026, 12, 10),
    ))

    assert dates == [
        date(2026, 12, 8),
        date(2026, 12, 9),
        date(2026, 12, 10),
    ]


def test_reconcile_batch_returns_passed_when_counts_match(monkeypatch):
    monkeypatch.setattr(reconciliation, "count_source_rows", lambda *args: 3)
    monkeypatch.setattr(reconciliation, "count_bronze_rows", lambda *args: 3)

    result = reconciliation.reconcile_batch(None, None, date(2026, 12, 8))

    assert set(result) == set(reconciliation.TRANSACTION_TABLES)
    assert all(table_result["passed"] for table_result in result.values())


def test_reconcile_batch_returns_failed_when_counts_mismatch(monkeypatch):
    monkeypatch.setattr(reconciliation, "count_source_rows", lambda *args: 3)
    monkeypatch.setattr(reconciliation, "count_bronze_rows", lambda *args: 2)

    result = reconciliation.reconcile_batch(None, None, date(2026, 12, 8))

    assert all(not table_result["passed"] for table_result in result.values())


def test_extract_parse_date_accepts_iso_format():
    assert extract_to_bronze.parse_date("2026-12-08") == date(2026, 12, 8)


def test_simulation_parse_date_accepts_iso_format():
    assert simulate_daily_orders.parse_date("2026-12-08") == date(2026, 12, 8)


def test_get_engine_builds_postgres_url(monkeypatch):
    monkeypatch.setenv("POSTGRES_HOST", "localhost")
    monkeypatch.setenv("POSTGRES_PORT", "5432")
    monkeypatch.setenv("POSTGRES_USER", "postgres")
    monkeypatch.setenv("POSTGRES_PASSWORD", "secret")
    monkeypatch.setenv("MERIDIAN_SOURCE_DB", "meridian_source")

    engine = db.get_source_engine()

    assert engine.url.database == "meridian_source"
    assert engine.url.host == "localhost"
    assert engine.url.port == 5432
    engine.dispose()
