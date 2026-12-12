
      update "meridian_dwh"."silver"."snapshot_customers"
    set dbt_valid_to = DBT_INTERNAL_SOURCE.dbt_valid_to
    from "snapshot_customers__dbt_tmp072635168214" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_scd_id::text = "meridian_dwh"."silver"."snapshot_customers".dbt_scd_id::text
      and DBT_INTERNAL_SOURCE.dbt_change_type::text in ('update'::text, 'delete'::text)
      
        and "meridian_dwh"."silver"."snapshot_customers".dbt_valid_to is null;
      


    insert into "meridian_dwh"."silver"."snapshot_customers" ("customer_id", "customer_unique_id", "customer_zip_code_prefix", "customer_city", "customer_state", "dbt_updated_at", "dbt_valid_from", "dbt_valid_to", "dbt_scd_id")
    select DBT_INTERNAL_SOURCE."customer_id",DBT_INTERNAL_SOURCE."customer_unique_id",DBT_INTERNAL_SOURCE."customer_zip_code_prefix",DBT_INTERNAL_SOURCE."customer_city",DBT_INTERNAL_SOURCE."customer_state",DBT_INTERNAL_SOURCE."dbt_updated_at",DBT_INTERNAL_SOURCE."dbt_valid_from",DBT_INTERNAL_SOURCE."dbt_valid_to",DBT_INTERNAL_SOURCE."dbt_scd_id"
    from "snapshot_customers__dbt_tmp072635168214" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_change_type::text = 'insert'::text;

  