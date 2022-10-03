{{
    config(
        enabled=false,
        tags=['daily']
    )
}}

select id as task_id
	, json_extract_path_text(json_extract_array_element_text(custom_fields, (data_int__zero_to_n.num)::int), 'id', true) as custom_fields_id
	, json_extract_path_text(json_extract_array_element_text(custom_fields, (data_int__zero_to_n.num)::int), 'type', true) as custom_fields_type
	, json_extract_path_text(json_extract_array_element_text(custom_fields, (data_int__zero_to_n.num)::int), 'name', true) as custom_fields_name
	, nullif(json_extract_path_text(json_extract_array_element_text(custom_fields, (data_int__zero_to_n.num)::int), 'value', true), '') as custom_fields_value
from {{ref('data_ckp_tasks')}} as data_ckp_tasks,
    (select num from {{ref('data_int__zero_to_n')}} where num < 30) as data_int__zero_to_n
where 1=1
    and data_int__zero_to_n.num < JSON_ARRAY_LENGTH(data_ckp_tasks.custom_fields)
