{{
	config(
		materialized="incremental",
		unique_key="codsessao",
        enabled=true,
        tags=["netpdv"]
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by codsessao order by coalesce(py_timestamp, '1900-01-01'::datetime) desc) as rnk
    from {{source('spectrum','lnd_net_clientedata')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select codsessao
    , codevento
    , {{ normalize_null_values('descricao', '') }}
    , {{ normalize_null_values('dtminicio', 'datetime') }}
    , {{ normalize_null_values('dtmfim', 'datetime') }}
    , py_timestamp
from cte_table
where rnk = 1
