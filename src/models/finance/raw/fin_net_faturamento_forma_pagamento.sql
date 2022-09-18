{{
	config(
		materialized="table",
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
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and ((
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
        ))
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
            and dms_timestamp > getdate() - interval '5 hours'
        {% endif -%}
    {% endif -%}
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
