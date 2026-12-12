
  create view "meridian_dwh"."silver"."stg_geolocation__dbt_tmp"
    
    
  as (
    WITH source_geolocation AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."geolocation"
)

SELECT
    NULLIF(TRIM(geolocation_zip_code_prefix), '') AS geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    NULLIF(TRIM(geolocation_city), '') AS geolocation_city,
    NULLIF(UPPER(TRIM(geolocation_state)), '') AS geolocation_state,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_geolocation
  );