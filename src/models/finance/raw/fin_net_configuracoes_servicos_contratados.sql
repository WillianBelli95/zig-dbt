{{
	config(
		materialized="incremental",
        unique_key="dms_id",
		tags=["hourly"],
        enabled=true,
        post_hook="delete from {{ this }} where dms_id in (
            'c0bec743d88be2dfad01a4d521cc74a6f72af5c80bf00d33912c11677277a896',
            'bd832f4754fde97187842fa03b314519c7f860b03f7eb2f7eba240aea07e63ab',
            'de003c995b2ab73c12fa0133cae906f43c863fe365c88f40676315b5f7b3a879'
        )"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_configuracoes_servicos_contratados')}}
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
select dms_id
    , {{ normalize_null_values('codevento', 'int') }} as codevento
    , {{ normalize_null_values('codcontrato', 'int') }} as codcontrato
    , {{ normalize_null_values('codservico', 'int') }} as codservico
    , servico
    , tipocobrancaservico
    , {{ normalize_null_values('valorreferencia', 'float') }} as valorreferencia
    , {{ normalize_null_values('valorinicial', 'float') }} as valorinicial
    , {{ normalize_null_values('valorfinal') }} as valorfinal
    , dms_timestamp
from cte_table
where rnk = 1
