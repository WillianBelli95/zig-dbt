{{
    config(
        materialized="incremental",
        unique_key="dbt_id",
        enabled=true,
        tags=["daily"]
    )
}}

with cte_table as (
    select
        lnd_ckp_task.id as task_id
        , json_extract_array_element_text(assignees, (data_int__zero_to_n.num+1)::int) as assignees
        , py_timestamp
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from
        {{source('spectrum','lnd_ckp_task')}} as lnd_ckp_task,
        (select num from {{ref('data_int__zero_to_n')}} where num <= 15) as data_int__zero_to_n
    where 1=1
        and assignees <> '[]'
        and data_int__zero_to_n.num+1 < JSON_ARRAY_LENGTH(assignees)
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
select
    md5(task_id || json_extract_path_text(assignees, 'id', true)) as dbt_id
    , task_id
    , json_extract_path_text(assignees, 'id', true) as assignees_id
    , json_extract_path_text(assignees, 'username', true) as assignees_username
    , json_extract_path_text(assignees, 'initials', true) as assignees_initials
    , json_extract_path_text(assignees, 'email', true) as assignees_email
    , {{ normalize_null_values("nullif(json_extract_path_text('assignees', 'profilePicture', true), '')", '') }} as assignees_profile_picture
    , py_timestamp
from cte_table
where rnk = 1