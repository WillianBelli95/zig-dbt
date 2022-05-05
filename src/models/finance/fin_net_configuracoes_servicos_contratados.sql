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
    from {{source('spectrum','lnd_net_configuracoes_servicos_contratados')}}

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
