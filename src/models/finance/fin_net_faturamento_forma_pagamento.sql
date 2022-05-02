{{
	config(
		materialized="incremental",
        unique_key="dms_id",
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_faturamento_forma_pagamento')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
        {% endif %}
    {% endif %}
)
select dms_id
    , {{ normalize_null_values('CodEvento', 'int') }}
    , {{ normalize_null_values('CodSessao', 'int') }}
    , {{ normalize_null_values('CodContrato', 'int')}}
    , {{ normalize_null_values('DataReferencia', 'date') }}
    , {{ normalize_null_values('CodFormaPagamento', 'int') }}
    , FormaPagamento
    , Adquirente
    , {{ normalize_null_values('Valor', 'float') }}
    , Origem
    , TipoEquipamento
from cte_table
where rnk = 1
