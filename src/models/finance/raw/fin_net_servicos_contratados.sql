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
    from {{source('spectrum','lnd_net_servicos_contratados')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select dms_id
    , {{ normalize_null_values('codcontrato', 'bigint') }} as codcontrato
    , {{ normalize_null_values('codevento', 'bigint') }} as codevento
    , {{ normalize_null_values('codservico', 'bigint') }} as codservico
    , servico
    , condicaopagamento
    , formapagamento
    , cobranca
    , {{ normalize_null_values('prazolimiteantecipado', 'date') }} as prazolimiteantecipado
    , {{ normalize_null_values('qtddiaspostecipado', 'bigint') }} as qtddiaspostecipado
    , condicaoparcelamento
    , dms_timestamp
from cte_table
where rnk = 1