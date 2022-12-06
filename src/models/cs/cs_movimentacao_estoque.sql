{{
	config(
		materialized="incremental",
        unique_key="dbt_id",
        enabled=true,
        tags=['cs_estoque']
	)
}}

with cte_table as (
    select
        *
        , rank() over(partition by "file_name" order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_xls_movimentacao_cs_equipamento')}}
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
        {% endif -%}
    {% endif -%}
),
cte_final as (
    select
        upper({{ normalize_null_values('codigo', '') }}) as codigo,
        '1' as quantidade,
        {{ normalize_null_values('origem', '') }} as origem,
        {{ normalize_null_values('origem_id', '') }} as origem_id,
        {{ normalize_null_values('destino', '') }} as destino,
        {{ normalize_null_values('destino_id', '') }} as destino_id,
        {{ normalize_null_values('polo', '') }} as polo,
        {{ normalize_null_values('tipo_local', '') }} as tipo_local,
        "file_name",
        date_register,
        true as unitario,
        md5(codigo || "file_name") as dbt_id,
        py_timestamp
    from cte_table as original_table
    where rnk = 1

    union all

    select
        upper({{ normalize_null_values('contavel', '') }}) as codigo,
        {{ normalize_null_values('qtd_contavel', '') }} as quantidade,
        {{ normalize_null_values('origem', '') }} as origem,
        {{ normalize_null_values('origem_id', '') }} as origem_id,
        {{ normalize_null_values('destino', '') }} as destino,
        {{ normalize_null_values('destino_id', '') }} as destino_id,
        {{ normalize_null_values('polo', '') }} as polo,
        {{ normalize_null_values('tipo_local', '') }} as tipo_local,
        "file_name",
        date_register,
        false as unitario,
        md5(codigo || "file_name") as dbt_id,
        py_timestamp
    from cte_table as original_table
    where rnk = 1
)
, cte_coalesce as (
    select
        {{ remove_accents('codigo') }} as codigo,
        case
            when unitario then coalesce(nullif(regexp_replace(quantidade, '([^0-9])', '', 1, 'ip'), ''), '1')
            else nullif(regexp_replace(quantidade, '([^0-9])', '', 1, 'ip'), '')
	    end::float::int as quantidade,
        origem,
        origem_id,
        destino,
        destino_id,
        polo,
        tipo_local,
        "file_name",
        date_register,
        unitario,
        dbt_id,
        py_timestamp
    from cte_final
    where
        codigo <> ''
        and codigo is not null
)
select 
        trim(replace(regexp_replace(codigo, '([SN^])', '', 1, 'ip'),'PDV ', 'PDV'))::text as codigo
        , quantidade
        , origem
        , origem_id
        , destino
        , destino_id
        , polo
        , tipo_local
        , "file_name"
        , date_register
        , unitario
        , dbt_id
        , py_timestamp  
from cte_coalesce
where quantidade > 0