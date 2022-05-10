{{
	config(
		materialized="incremental",
		unique_key="codsessao",
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by codsessao order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk
    from {{source('spectrum','lnd_net_clientedata')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, current_date), date_part(day, current_date - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select codsessao
    , codevento
    , {{ normalize_null_values('descricao', '') }}
    , {{ normalize_null_values('dtminicio', 'datetime') }}
    , {{ normalize_null_values('dtmfim', 'datetime') }}
    , py_timestamp
from cte_table
where rnk = 1
