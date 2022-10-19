{{
    config(
        enabled=true,
        materialized="incremental",
        unique_key="dbt_id"
    )
}}

with cte_table as (
    select
        *,
        md5(datahora || operacao || documento) as dbt_id,
        row_number() over(partition by dbt_id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_net_extrato_operacoes') }}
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
)
select
    dbt_id,
    nome,
    {{ normalize_null_values('idvinculado', '') }} as idvinculado,
    {{ normalize_null_values('datahora', 'datetime') }} as datahora,
    {{ normalize_null_values('valor', 'float') }} as valor,
    {{ normalize_null_values('valorbonus', 'float') }} as valorbonus,
    {{ normalize_null_values('operacao', '') }} as operacao,
    {{ normalize_null_values('status', '') }} as status,
    {{ normalize_null_values('idresgatado', '') }} as idresgatado,
    {{ normalize_null_values('transacaopaypal', '') }} as transacaopaypal,
    {{ normalize_null_values('documento', '') }} as documento,
    {{ normalize_null_values('email', '') }} as email,
    {{ normalize_null_values('pontoresgate', '') }} as pontoresgate,
    {{ normalize_null_values('remanescente', '') }} as remanescente,
    {{ normalize_null_values('vchmeiodepagamente', '') }} as vchmeiodepagamento,
    {{ normalize_null_values('vchultimosdigitoscartao', '') }} as vchultimosdigitoscartao,
    {{ normalize_null_values('vchbandeiracartao', '') }} as vchbandeiracartao,
    py_timestamp
from
    cte_table
where
    rnk = 1