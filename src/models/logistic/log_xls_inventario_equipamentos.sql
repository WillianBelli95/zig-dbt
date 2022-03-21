{{
	config(
		materialized="table"
	)
}}

with cte_table as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_inventario_equipamentos')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in ( date_part(day, getdate() + interval '1 days'), date_part(day, getdate()) )
        {% else %}
            and partition_2::int in ( date_part(day, getdate() + interval '1 days'), date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% endif %}
    {% endif %}
)
select original_table.*
from {{source('spectrum','lnd_xls_inventario_equipamentos')}} as original_table
where original_table.py_timestamp = (select py_timestamp from cte_table)
