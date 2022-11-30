{{
    config(
        materialized="incremental",
        unique_key="id",
        enabled=true
    )
}}

with cte_table as (
    select
        task_id,
        json_extract_path_text(json_status, 'current_status', 'status', true) as current_status,
        json_extract_path_text(json_status, 'current_status', 'total_time', 'by_minute', true) as total_time_by_minute,
        json_extract_path_text(json_status, 'current_status', 'total_time', 'since', true) as current_total_time_since,
        json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int), 'status', true) as "status_name",
        json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int), 'type', true) as "status_type",
        json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int), 'orderindex', true) as "status_orderindex",
        json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int), 'total_time', 'since', true) as "status_since",
        json_extract_path_text(json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int), 'total_time', 'by_minute', true) as "status_by_minute"
    from {{ source('spectrum', 'lnd_ckp_task_history')}}, (select num from {{ ref('data_int__zero_to_n')}} where num < 20) as cte_num
    where 1=1
        and cte_num.num < json_array_length(json_extract_path_text(json_status, 'status_history', true))
)
select
    *,
    md5(task_id || status_name) as id
from cte_table
