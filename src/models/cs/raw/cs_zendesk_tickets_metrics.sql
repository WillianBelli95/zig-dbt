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
    from {{ source('spectrum', 'lnd_zen_ticket_metrics') }}
    where 1=1
    {{ incremental_partition_where() }}
)


        select 
            "id" as id, 
            "url",
            "ticket_id",
            {{normalize_null_values('created_at','datetime') }} as created_at, 
            {{normalize_null_values('updated_at','datetime') }} as updated_at,
            "group_stations",
            "assignee_stations", 
            "reopens", 
            "replies", 
            {{normalize_null_values('assignee_updated_at','datetime') }} as assignee_updated_at,
            {{normalize_null_values('requester_updated_at','datetime') }} as requester_updated_at,
            {{normalize_null_values('status_updated_at','datetime') }} as status_updated_at,
            {{normalize_null_values('initially_assigned_at','datetime') }} as initially_assigned_at,
            {{normalize_null_values('assigned_at','datetime') }} as assigned_at,
            {{normalize_null_values('solved_at','datetime') }} as solved_at,
            {{normalize_null_values('latest_comment_added_at','datetime') }} as latest_comment_added_at,  
            json_extract_path_text("reply_time_in_minutes", 'calendar',  true) as reply_time_in_minutes_calendar,  
            json_extract_path_text("reply_time_in_minutes", 'business',  true) as reply_time_in_minutes_business, 
            json_extract_path_text("first_resolution_time_in_minutes", 'calendar',  true) as first_resolution_time_in_minutes_calendar,                          
            json_extract_path_text("first_resolution_time_in_minutes", 'business',  true) as first_resolution_time_in_minutes_business,
            json_extract_path_text("full_resolution_time_in_minutes", 'calendar',  true) as full_resolution_time_in_minutes_calendar,                          
            json_extract_path_text("full_resolution_time_in_minutes", 'business',  true) as full_resolution_time_in_minutes_business,   
            json_extract_path_text("agent_wait_time_in_minutes", 'calendar',  true) as agent_wait_time_in_minutes_calendar,                          
            json_extract_path_text("agent_wait_time_in_minutes", 'business',  true) as agent_wait_time_in_minutes_business,    
            json_extract_path_text("requester_wait_time_in_minutes", 'calendar',  true) as requester_wait_time_in_minutes_calendar,                          
            json_extract_path_text("requester_wait_time_in_minutes", 'business',  true) as requester_wait_time_in_minutes_business,     
            json_extract_path_text("on_hold_time_in_minutes", 'calendar',  true) as on_hold_time_in_minutes_calendar,                          
            json_extract_path_text("on_hold_time_in_minutes", 'business',  true) as on_hold_time_in_minutes_business,
            json_extract_path_text("reply_time_in_seconds", 'calendar',  true) as reply_time_in_seconds_calendar,                          
            {{normalize_null_values('custom_status_updated_at','datetime') }} as custom_status_updated_at            
                                                       

        from cte_table
            where rnk = 1



            



