{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='id',
        tags=['hourly']
    )
}}

{% set pivot_columns_query %}
with cte_table as (
    select {{ normalize_column_name('custom_field_name') }} as custom_field_name
    from {{ ref('data_ckp_tasks') }}
    join {{ ref('data_ckp_task_custom_fields') }} using(id)
    where space_id = '61023227'
    group by 1
)
select
    '\'' || listagg(custom_field_name, '\', \'') within group (order by custom_field_name) || '\''
from cte_table
where 1=1
    and custom_field_name <> '94'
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
        status_status as task_status,
        date_created as dt_criacao,
        date_updated as dt_atualizacao,
        list_name as lista,
        project_name as projeto,
        cast({{ normalize_column_name('custom_field_name') }} as varchar) as custom_field_name,
        custom_field_value,
        data_ckp_tasks.py_timestamp
    from {{ ref('data_ckp_tasks') }}
    join {{ ref('data_ckp_task_custom_fields') }} using(id)
    where 1=1
        and space_id = '61023227'
        {% if is_incremental() %}
        and data_ckp_tasks.py_timestamp >= (select max(py_timestamp) from {{ this }})
        {% endif %}
)
select *
from cte_table
pivot(
	max(custom_field_value) for custom_field_name in ( {{ exec_result_list }} )
)
