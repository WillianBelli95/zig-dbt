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
        , rank() over(partition by "datareferencia" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_faturamento_forma_pagamento')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select dms_id
    , {{ normalize_null_values('CodEvento', 'int') }} as CodEvento
    , {{ normalize_null_values('CodSessao', 'int') }} as CodSessao
    , {{ normalize_null_values('CodContrato', 'int')}} as CodContrato
    , {{ normalize_null_values('DataReferencia', 'date') }} as DataReferencia
    , {{ normalize_null_values('CodFormaPagamento', 'int') }} as CodFormaPagamento
    , FormaPagamento
    , Adquirente
    , {{ normalize_null_values('Valor', 'float') }} as Valor
    , Origem
    , TipoEquipamento
    , case considerafaturamento when 'True' then true else false end as considerafaturamento
    , dms_timestamp
from cte_table
where rnk = 1
