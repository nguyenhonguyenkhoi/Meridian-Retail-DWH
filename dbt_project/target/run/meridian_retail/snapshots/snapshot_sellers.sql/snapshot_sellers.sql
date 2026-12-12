
      update "meridian_dwh"."silver"."snapshot_sellers"
    set dbt_valid_to = DBT_INTERNAL_SOURCE.dbt_valid_to
    from "snapshot_sellers__dbt_tmp072635117615" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_scd_id::text = "meridian_dwh"."silver"."snapshot_sellers".dbt_scd_id::text
      and DBT_INTERNAL_SOURCE.dbt_change_type::text in ('update'::text, 'delete'::text)
      
        and "meridian_dwh"."silver"."snapshot_sellers".dbt_valid_to is null;
      


    insert into "meridian_dwh"."silver"."snapshot_sellers" ("seller_id", "seller_zip_code_prefix", "seller_city", "seller_state", "dbt_updated_at", "dbt_valid_from", "dbt_valid_to", "dbt_scd_id")
    select DBT_INTERNAL_SOURCE."seller_id",DBT_INTERNAL_SOURCE."seller_zip_code_prefix",DBT_INTERNAL_SOURCE."seller_city",DBT_INTERNAL_SOURCE."seller_state",DBT_INTERNAL_SOURCE."dbt_updated_at",DBT_INTERNAL_SOURCE."dbt_valid_from",DBT_INTERNAL_SOURCE."dbt_valid_to",DBT_INTERNAL_SOURCE."dbt_scd_id"
    from "snapshot_sellers__dbt_tmp072635117615" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_change_type::text = 'insert'::text;

  