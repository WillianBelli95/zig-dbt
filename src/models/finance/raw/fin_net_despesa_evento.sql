{{
	config(
		materialized="incremental",
        unique_key="dms_id",
		tags=["hourly"],
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_despesa_evento')}}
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
select
    {{ normalize_null_values('dms_id', '') }} as dms_id,
    {{ normalize_null_values('codevento', 'int') }} as codevento,
    {{ normalize_null_values('codcontrato', 'int') }} as codcontrato,
    {{ normalize_null_values('codsessao', 'int') }} as codsessao,
    {{ normalize_null_values('datareferencia', 'date') }} as datareferencia,
    {{ normalize_null_values('statusfechamento', '') }} as statusfechamento,
    {{ normalize_null_values('datafechamento', 'datetime') }} as datafechamento,
    {{ normalize_null_values('despesa', '') }} as despesa,
    {{ normalize_null_values('fornecidocliente', '') }} as fornecidocliente,
    {{ normalize_null_values('pago', '') }} as pago,
    {{ normalize_null_values('quantidade', 'int') }} as quantidade,
    {{ normalize_null_values('valorunitario', 'float') }} as valorunitario,
    {{ normalize_null_values('valortotal', 'float') }} as valortotal,
    {{ normalize_null_values('categoria', '') }} as categoria,
    dms_timestamp
from cte_table
where rnk = 1
