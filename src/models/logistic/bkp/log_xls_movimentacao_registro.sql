{{
	config(
		materialized="incremental",
        unique_key = "id",
		tags=["hourly"],
        enabled=false
	)
}}

{% set table_id = 'md5(file_name || codigo)' %}

with cte_table as (
    select file_name
        , max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_registro')}}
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
    group by file_name
)
, cte_final_table as (
    select translate(replace(trim(upper(original_table.codigo)), '\'', ''), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
        , original_table.origem_id
        , trim(upper(original_table.origem)) as origem
        , original_table.destino_id
        , trim(upper(original_table.destino)) as destino
        , {{ normalize_null_values('polo', '') }} as polo
        , {{ normalize_null_values('tipo_local', '') }} as tipo_local
        , {{ normalize_null_values("replace(regexp_replace(qtd, '([^0-9])', '', 1, 'ip'), ' ', '0')", 'bigint') }} as qtd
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
)
select *
    , {{table_id}} as id
from cte_final_table
