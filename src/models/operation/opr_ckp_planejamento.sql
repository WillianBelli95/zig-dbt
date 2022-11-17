{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='id'
    )
}}

{% set pivot_columns_query %}
with cte_table as (
    select custom_field_name
    from {{ ref('data_ckp_tasks') }}
    join {{ ref('data_ckp_task_custom_fields') }} using(id)
    where space_id = '60989148'
    group by 1
)
select
    '\'' || listagg(custom_field_name, '\', \'') || '\''
from cte_table
{% endset %}

{% set pivot_columns = run_query(pivot_columns_query) %}

{% if execute %}
    {% set exec_result_list = pivot_columns.columns[0][0] %}
{% else %}
    {% set exec_result_list = ['*'] %}
{% endif %}

with cte_table as (
select
	id,
	name as task_name,
	status_status as status,
	date_created as dt_criacao,
	date_updated as dt_atualizacao,
	list_name as lista,
	project_name as projeto,
	custom_field_name,
	custom_field_value,
    data_ckp_tasks.py_timestamp
from {{ ref('data_ckp_tasks') }}
join {{ ref('data_ckp_task_custom_fields') }} using(id)
where 1=1
	and space_id = '60989148'
    {% if is_incremental() %}
    and data_ckp_tasks.py_timestamp >= (select max(py_timestamp) from {{ this }})
    {% endif %}
)
select *
from cte_table
pivot(
	max(custom_field_value) for custom_field_name in ( {{ exec_result_list }} )
)