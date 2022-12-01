{{
    config(
        enabled=true,
        materialized='incremental',
        unique_key='id'
    )
}}

with cte_table as (
    select
        *,
        row_number() over(partition by id order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_lst_advance_principal') }}
    where 1=1
        {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
        {% endif %}
)
select
    id,
    {{ normalize_null_values('created', 'datetime') }} as created,
    {{ normalize_null_values('pagamento', 'date') }} as pagamento,
    {{ normalize_null_values('placeeventoid', 'int') }} as placeeventoid,
    solu_x00e7__x00e3_oid as solucao,
    {{ normalize_null_values('valor', 'float') }} as valor,
    {{ normalize_null_values('taxa', 'float') }} as taxa,
    formadepagto,
    {{ normalize_null_values('vencimento', 'date') }} as vencimento,
    status,
    fluxo,
    contratoassinado,
    {{ normalize_null_values('assinaturadocontrato', 'date') }} as assinaturadocontrato,
    {{ normalize_null_values('cnpjid', 'int') }} as cnpjid,
    {{ normalize_null_values('valorpago', 'float') }} as valorpago,
    {{ normalize_null_values('saldo', 'float') }} as saldo,
    {{ normalize_null_values('vlrtaxa', 'float') }} as vlrtaxa,
    {{ normalize_null_values('qtdepagto', 'int') }} as qtdepagto,
    atualizarauto,
    {{ normalize_null_values('odata__x00da_ltimopagamento', 'date') }} as data_ultimo_pagamento,
    observa_x00e7__x00e3_o as observacao,
    {{ normalize_null_values('qtdeparcelas', 'int') }} as qtdeparcelas,
    {{ normalize_null_values('primeirovencimento', 'date') }} as primeirovencimento,
    {{ normalize_null_values('vlrlancdash', 'float') }} as vlrlancdash,
    lan_x00e7_ado_x0020_dash,
    {{ normalize_null_values('pagtovencido', 'float') }} as pagtovencido,
    py_timestamp
from cte_table
where 1=1
    and rnk = 1