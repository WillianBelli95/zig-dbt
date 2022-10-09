{{
	config(
		materialized="table",
		tags=["daily"],
        enabled=false
	)
}}

with cte_table as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_estoque_carga_inicial')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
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
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select modelo
    , trim(upper(numero_serie)) as numero_serie
    , localizacao
    , polo
    , tipo_de_local
    , origem
    , tipo_item
    , {{ normalize_null_values('quantidade', 'int') }} as quantidade
    , "file_name"
    , py_timestamp
from {{source('spectrum','lnd_xls_estoque_carga_inicial')}} as original_table
where original_table.py_timestamp = (select py_timestamp from cte_table)
