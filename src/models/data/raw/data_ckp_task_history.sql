{{
    config(
        materialized="incremental",
        unique_key="id",
        enabled=true
    )
}}

with cte_table as (select
    json_extract_array_element_text(json_extract_path_text(json_status, 'status_history', true), cte_num.num::int, true),
    *
from {{ source('spectrum', 'lnd_ckp_task_history')}}, (select num from {{ ref('data_int__zero_to_n')}} where num < 20) as cte_num
where 1=1
     and cte_num.num < json_array_length(json_extract_path_text(json_status, 'status_history', true))
)
 select *  from cte_table