
      update "meridian_dwh"."silver"."snapshot_products"
    set dbt_valid_to = DBT_INTERNAL_SOURCE.dbt_valid_to
    from "snapshot_products__dbt_tmp072635130573" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_scd_id::text = "meridian_dwh"."silver"."snapshot_products".dbt_scd_id::text
      and DBT_INTERNAL_SOURCE.dbt_change_type::text in ('update'::text, 'delete'::text)
      
        and "meridian_dwh"."silver"."snapshot_products".dbt_valid_to is null;
      


    insert into "meridian_dwh"."silver"."snapshot_products" ("product_id", "product_category_name", "product_category_name_english", "product_name_lenght", "product_description_lenght", "product_photos_qty", "product_weight_g", "product_length_cm", "product_height_cm", "product_width_cm", "dbt_updated_at", "dbt_valid_from", "dbt_valid_to", "dbt_scd_id")
    select DBT_INTERNAL_SOURCE."product_id",DBT_INTERNAL_SOURCE."product_category_name",DBT_INTERNAL_SOURCE."product_category_name_english",DBT_INTERNAL_SOURCE."product_name_lenght",DBT_INTERNAL_SOURCE."product_description_lenght",DBT_INTERNAL_SOURCE."product_photos_qty",DBT_INTERNAL_SOURCE."product_weight_g",DBT_INTERNAL_SOURCE."product_length_cm",DBT_INTERNAL_SOURCE."product_height_cm",DBT_INTERNAL_SOURCE."product_width_cm",DBT_INTERNAL_SOURCE."dbt_updated_at",DBT_INTERNAL_SOURCE."dbt_valid_from",DBT_INTERNAL_SOURCE."dbt_valid_to",DBT_INTERNAL_SOURCE."dbt_scd_id"
    from "snapshot_products__dbt_tmp072635130573" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_change_type::text = 'insert'::text;

  