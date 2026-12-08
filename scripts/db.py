import os
from pathlib import Path
from typing import Literal
from urllib.parse import quote_plus

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine


PROJECT_ROOT = Path(__file__).resolve().parents[1]
load_dotenv(PROJECT_ROOT / ".env")

DatabaseTarget = Literal["source", "dwh"]

DATABASE_ENV_VARS = {
    "source": "MERIDIAN_SOURCE_DB",
    "dwh": "MERIDIAN_DWH_DB",
}

def get_required_env(name: str) -> str:
    if value := os.getenv(name):
        return value
    raise RuntimeError(
        f"Chưa cấu hình biến môi trường {name}. "
        "Hãy kiểm tra file .env."
    )

def get_engine(database:DatabaseTarget ) -> Engine:
    if database not in DATABASE_ENV_VARS:
        raise ValueError(f"Database target {database} không được hỗ trợ")

    database_name = get_required_env(DATABASE_ENV_VARS[database])
    
    try:
        port = int(os.getenv("POSTGRES_PORT", "5432"))
    except ValueError as exc:
        raise ValueError("POSTGRES_PORT phải mang giá trị nguyên mới hợp lệ") from exc
    
    username = quote_plus(get_required_env("POSTGRES_USER"))
    password = quote_plus(get_required_env("POSTGRES_PASSWORD"))
    host = get_required_env("POSTGRES_HOST")

    url = (
        f"postgresql+psycopg2://{username}:{password}"
        f"@{host}:{port}/{database_name}"
    )
    
    return create_engine(
        url,
        pool_pre_ping=True,
        connect_args={"connect_timeout": 10},
    )

def get_source_engine() -> Engine:
    return get_engine("source")

def get_dwh_engine() -> Engine:
    return get_engine("dwh")

def test_connection(engine: Engine) -> tuple[str, int]:
    with engine.connect() as conn:
        row = conn.execute(
            text("SELECT current_database(), inet_server_port()")
        ).one()

    return str(row[0]), int(row[1])