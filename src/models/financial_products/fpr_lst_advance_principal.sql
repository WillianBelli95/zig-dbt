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
        and file_name is not null
    {{ incremental_partition_where() }}
)
select
    id,
    {{ normalize_null_values("split_part(placeevento_, '#', 2)", '') }} as placeeventoid,
    {{ normalize_null_values("split_part(nome_sistema, '#', 2)", '') }} as nome_sistema,
    {{ normalize_null_values("split_part(cnpj, '#', 2)", '') }} as cnpj,
    {{ normalize_null_values("split_part(cnpjrazaosocial, '#', 2)", '') }} as cnpj_razaosocial,
    {{ normalize_null_values("split_part(solucao, '#', 2)", '') }} as solucao,
    {{ normalize_null_values('valor', 'float') }} as valor,
    {{ normalize_null_values('liberacao_valor', 'date') }} as liberacao_valor,
    {{ normalize_null_values('taxa', 'float') }} as taxa,
    {{ normalize_null_values('taxa_am', 'float') }} as taxa_am,
    {{ normalize_null_values('forma_de_pagto', '') }} as formadepagto,
    {{ normalize_null_values('pagamento', 'date') }} as pagamento,
    {{ normalize_null_values('primeiro_vencimento', 'date') }} as primeiro_vencimento,
    {{ normalize_null_values('ultimo_vencimento', 'date') }} as ultimo_vencimento,
    {{ normalize_null_values('qtde_pagto', 'float') }} as qtde_pagto,
    {{ normalize_null_values('valor_pago', 'float') }} as valor_pago,
    {{ normalize_null_values("split_part(status, '#', 2)", '') }} as status,
    {{ normalize_null_values('fluxo', '') }} as fluxo,
    {{ normalize_null_values('contrato_assinado', '') }} as contrato_assinado,
    {{ normalize_null_values('assinaturadocontrato', 'date') }} as assinaturadocontrato,
    {{ normalize_null_values('atualizar_auto', '') }} as atualizar_auto,
    {{ normalize_null_values('cnpjid', 'int') }} as cnpjid,
    {{ normalize_null_values('valorpago', 'float') }} as valorpago,
    case
        when saldo ilike '%-%' then 0
        else {{ normalize_null_values("split_part(saldo, '#', 2)", 'float') }}
    end as saldo,
    {{ normalize_null_values('vlrtaxa', 'float') }} as vlrtaxa,
    {{ normalize_null_values('ultimo_pagamento', 'date') }} as ultimo_pagamento,
    {{ normalize_null_values('qtde_parcelas', 'int') }} as qtdeparcelas,
    {{ normalize_null_values('vlrlancdash', 'float') }} as vlrlancdash,
    {{ normalize_null_values('pagtovencido', 'float') }} as pagtovencido,
    observacao,
    py_timestamp
from cte_table
where 1=1
    and rnk = 1