
  create view "meridian_dwh"."silver"."stg_order_reviews__dbt_tmp"
    
    
  as (
    WITH source_order_reviews AS (
    SELECT *
    FROM "meridian_dwh"."bronze"."order_reviews"
)

SELECT
    NULLIF(TRIM(review_id), '') AS review_id,
    NULLIF(TRIM(order_id), '') AS order_id,
    review_score,
    NULLIF(TRIM(review_comment_title), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message), '') AS review_comment_message,

    review_creation_date
        AT TIME ZONE 'America/Sao_Paulo' AS review_creation_date,
    review_answer_timestamp
        AT TIME ZONE 'America/Sao_Paulo' AS review_answer_timestamp,

    source_loaded_at,
    source_batch_date,
    _batch_id,
    _ingested_at,
    _source_table
FROM source_order_reviews
  );