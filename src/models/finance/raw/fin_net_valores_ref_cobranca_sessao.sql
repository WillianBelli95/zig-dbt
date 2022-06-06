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
    from {{source('spectrum','lnd_net_valores_ref_cobranca_sessao')}}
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
    {{ normalize_null_values('codevento', 'bigint') }} as codevento
    , {{ normalize_null_values('codsessao', 'bigint') }} as codsessao
    , {{ normalize_null_values('datareferencia', 'datetime') }} as datareferencia
    , situacaofechamento
    , {{ normalize_null_values('datafechamento', 'datetime') }} as datafechamento
    , {{ normalize_null_values('qtdcartoesutilizados', 'bigint') }} as qtdcartoesutilizados
    , {{ normalize_null_values('qtdpessoas', 'bigint') }} as qtdpessoas
    , {{ normalize_null_values('qtdterminais', 'bigint') }} as qtdterminais
    , {{ normalize_null_values('qtdnotasfiscais', 'bigint') }} as qtdnotasfiscais
    , dms_id
    , dms_timestamp
from cte_table
where rnk = 1
