{{
	config(
		materialized="table"
	)
}}

with cte_table as (
    select file_name
        , max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_registro')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
    group by file_name
)
select original_table.codigo
    , original_table.origem_id
    , original_table.origem
    , original_table.destino_id
    , original_table.destino
    , {{ normalize_null_values('polo', '') }} as polo
    , {{ normalize_null_values('tipo_local', '') }} as tipo_local
    , {{ normalize_null_values("replace(regexp_replace('Passwd7 plain A1234 a1234', '(?=[^ ]*[A-z])[^ ]+', '', 1, 'ip'), ' ', '0')", 'int') }} as qtd
    , original_table.date_register
    , original_table.file_name
    , original_table.py_timestamp
from {{source('spectrum','lnd_xls_movimentacao_registro')}} as original_table
join cte_table
    on original_table.file_name = cte_table.file_name
    and original_table.py_timestamp = cte_table.py_timestamp
where original_table.codigo is not null
    and original_table.codigo <> ''
    and original_table.codigo <> '0'
    
