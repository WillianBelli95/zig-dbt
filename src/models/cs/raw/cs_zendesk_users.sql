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
    from {{ source('spectrum', 'lnd_zen_users') }}
    where 1=1
    {{ incremental_partition_where() }}
)


        select 
            "id" as user_id, 
            "url", 
            "name" as user_name,
            "email",
            {{normalize_null_values('created_at','datetime') }} as created_at, 
            {{normalize_null_values('updated_at','datetime') }} as updated_at,
            "phone", 
            "shared_phone_number", 
            "organization_id", 
            "role", 
            "verified", 
            "tags", 
            "alias", 
            "active", 
            {{normalize_null_values('last_login_at','datetime') }} as last_login_at,
            "suspended", 
            "default_group_id", 
            json_extract_path_text("user_fields", 'social_messaging_user_info',  true) as social_messaging_user_info,  
            json_extract_path_text("user_fields", 'whatsapp',  true) as whatsapp 


        from cte_table
            where rnk = 1



            



