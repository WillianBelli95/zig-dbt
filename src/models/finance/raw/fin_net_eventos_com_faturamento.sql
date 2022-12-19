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
    from {{source('spectrum','lnd_net_eventos_com_faturamento')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select
    dms_id,
    {{ normalize_null_values('codevento', 'int') }} as codevento,
    {{ normalize_null_values('codcontrato', 'int') }} as codcontrato,
    {{ normalize_null_values('codsessao', 'int') }} as codsessao,
    sessao,
    {{ normalize_null_values('datareferencia', 'date') }} as datareferencia,
    situacaofechamento,
    {{ normalize_null_values('datafechamentoevento', 'datetime') }} as datafechamentoevento,
    dms_timestamp
from cte_table
where rnk = 1
