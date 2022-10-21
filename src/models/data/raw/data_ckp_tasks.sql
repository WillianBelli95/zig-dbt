{{
    config(
        materialized="incremental",
        unique_key="id",
        enabled=true
    )
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_ckp_task')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and ((
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        ))
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select id
    , {{ normalize_null_values('custom_id', '') }} as custom_id
    , {{ normalize_null_values("name", '') }} as "name"
    , {{ normalize_null_values('text_content', '') }} as text_content
    , {{ normalize_null_values("description", '') }} as "description"
    , nullif(json_extract_path_text("status", 'status', true), '') as status_status
    , nullif(json_extract_path_text("status", 'type', true), '') as status_type
    , nullif(json_extract_path_text("status", 'orderindex', true), '')::int as status_orderindex
    , {{ normalize_null_values('orderindex', 'float') }} as orderindex
    , timestamp 'epoch' + substring(date_created, -2, len(date_created))::int * interval '1 second' as date_created
    , timestamp 'epoch' + substring({{ normalize_null_values('date_updated', '') }}, -2, len({{ normalize_null_values('date_updated', '') }}))::int * interval '1 second' as date_updated
    , timestamp 'epoch' + substring({{ normalize_null_values('date_closed', '') }}, -2, len({{ normalize_null_values('date_updated', '') }}))::int * interval '1 second' as date_closed
    , case archived when 'True' then true else false end as archived
    , nullif(json_extract_path_text("creator", 'id', true), '') as creator_id
    , nullif(json_extract_path_text("creator", 'username', true), '') as creator_username
    , {{ normalize_null_values('nullif(json_extract_path_text("creator", \'profilePicture\', true), \'\')', '') }} as creator_profile_picture
    , assignees
    , watchers
    , checklists
    , tags
    , {{ normalize_null_values('parent', '') }} as parent
    , nullif(json_extract_path_text("priority", 'id', true), '') as priority_id
    , nullif(json_extract_path_text("priority", 'priority', true), '') as priority_priority
    , nullif(json_extract_path_text("priority", 'orderindex', true), '') as priority_orderindex
    , timestamp 'epoch' + substring({{ normalize_null_values('due_date', '') }}, -2, len({{ normalize_null_values('due_date', '') }}))::int * interval '1 second' as due_date
    , timestamp 'epoch' + substring({{ normalize_null_values('start_date', '') }}, -2, len({{ normalize_null_values('start_date', '') }}))::int * interval '1 second' as "start_date"
    , {{ normalize_null_values('points', 'int') }} as points
    , {{ normalize_null_values('time_estimate', 'int') }} as time_estimate
    --, custom_fields::varchar(max) as custom_fields
    , dependencies
    , linked_tasks
    , team_id
    , "url"
    , permission_level
    , nullif(json_extract_path_text("list", 'id', true), '') as list_id
    , nullif(json_extract_path_text("list", 'name', true), '') as list_name
    , nullif(json_extract_path_text("project", 'id', true), '') as project_id
    , nullif(json_extract_path_text("project", 'name', true), '') as project_name
    , nullif(json_extract_path_text("folder", 'id', true), '') as folder_id
    , nullif(json_extract_path_text("folder", 'name', true), '') as folder_name
    , nullif(json_extract_path_text("space", 'id', true), '') as space_id
    , {{ normalize_null_values('time_spent', 'float') }} as time_spent
    , py_timestamp
from cte_table
where rnk = 1