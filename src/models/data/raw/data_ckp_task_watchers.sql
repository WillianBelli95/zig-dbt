{{
    config(
        enabled=false,
        tags=["daily"]
    )
}}

with cte_table as (
    select
        lnd_ckp_task.id as task_id
        , json_extract_array_element_text(watchers, (data_int__zero_to_n.num+1)::int) as watchers
        , py_timestamp
        , row_number() over(partition by id order by py_timestamp desc) as rnk
    from
        {{ref('lnd_ckp_task')}} as lnd_ckp_task,
        (select num from {{ref('data_int__zero_to_n')}} where num <= 15) as data_int__zero_to_n
    where 1=1
        and watchers <> '[]'
        and data_int__zero_to_n.num+1 < JSON_ARRAY_LENGTH(watchers)
)
select
    md5(task_id || json_extract_path_text(watchers, 'id', true)) as dbt_id
    , task_id
    , json_extract_path_text(watchers, 'id', true) as watchers_id
    , json_extract_path_text(watchers, 'username', true) as watchers_username
    , json_extract_path_text(watchers, 'initials', true) as watchers_initials
    , json_extract_path_text(watchers, 'email', true) as watchers_email
    , {{ normalize_null_values("nullif(json_extract_path_text(watchers, 'profilePicture', true), '')", '') }} as watchers_profile_picture
    , py_timestamp
from cte_table
where rnk = 1