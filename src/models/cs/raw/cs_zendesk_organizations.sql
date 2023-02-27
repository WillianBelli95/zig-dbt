{{
    config(
        enabled=true,
        materialized="incremental",
        unique_id="dbt_id"
    )
}}
{%set dbt_id = "md5(id)"%}

with cte_table as (
    select
        *,
        {{dbt_id}} as dbt_id,
        row_number() over(partition by {{dbt_id}} order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_zen_organizations') }}
    where 1=1
    {{ incremental_partition_where() }}
)


        select 
             {{normalize_null_values('id','bigint') }} as id, 
            "url", 
            "name" as place_name,
            "shared_tickets", 
            "shared_comments", 
            "external_id" as zig_place_id,
            {{normalize_null_values('created_at','datetime') }} as created_at, 
            {{normalize_null_values('updated_at','datetime') }} as updated_at,
            {{normalize_null_values("group_id",'bigint') }} as group_id, 
            "tags" as tags, 
            json_extract_path_text("organization_fields", 'organizacao',  true) as organization,  
            json_extract_path_text("organization_fields", 'polo',  true) as polo 


        from cte_table
            where rnk = 1



            



