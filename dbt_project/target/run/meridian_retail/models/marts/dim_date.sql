
  
    

  create  table "meridian_dwh"."gold"."dim_date__dbt_tmp"
  
  
    as
  
  (
    

WITH date_bounds AS (
    SELECT
        MIN(source_batch_date) AS min_date,
        MAX(source_batch_date) AS max_date
    FROM "meridian_dwh"."silver"."int_orders_enriched"
),

date_spine AS (
    SELECT generate_series(
        min_date,
        max_date,
        INTERVAL '1 day'
    )::date AS full_date
    FROM date_bounds
)

SELECT
    TO_CHAR(full_date, 'YYYYMMDD')::integer AS date_key,
    full_date,

    EXTRACT(YEAR FROM full_date)::integer AS year_number,
    EXTRACT(QUARTER FROM full_date)::integer AS quarter_number,
    TO_CHAR(full_date, 'YYYY-"Q"Q') AS year_quarter,
    EXTRACT(MONTH FROM full_date)::integer AS month_number,
    TO_CHAR(full_date, 'Month') AS month_name,
    TO_CHAR(full_date, 'YYYY-MM') AS year_month,

    EXTRACT(DAY FROM full_date)::integer AS day_of_month,
    EXTRACT(DOW FROM full_date)::integer AS day_of_week,
    TO_CHAR(full_date, 'Day') AS day_name,
    EXTRACT(DOY FROM full_date)::integer AS day_of_year,

    CASE
        WHEN EXTRACT(DOW FROM full_date) IN (0, 6)
        THEN TRUE
        ELSE FALSE
    END AS is_weekend
FROM date_spine
  );
  