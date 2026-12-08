from sqlalchemy import text

from db import get_dwh_engine


STALE_TABLES = (
    "dim_customers",
    "dim_date",
    "dim_products",
    "dim_sellers",
    "fct_orders",
    "fct_order_items",
    "mart_delivery_sla",
    "mart_sales_performance",
)


def main() -> None:
    engine = get_dwh_engine()
    dropped = []

    with engine.begin() as connection:
        for table_name in STALE_TABLES:
            relation = f"silver.{table_name}"
            exists = connection.execute(
                text("SELECT to_regclass(:relation)"),
                {"relation": relation},
            ).scalar()

            if exists:
                connection.execute(text(f"DROP TABLE {relation} CASCADE"))
                dropped.append(relation)

    if dropped:
        print("Dropped:")
        print("\n".join(dropped))
    else:
        print("No stale analytical tables found in silver")


if __name__ == "__main__":
    main()
