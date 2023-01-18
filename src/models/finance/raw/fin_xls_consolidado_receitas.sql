{{
    config(
        enabled=true
    )
}}

with cte_table as (
    select *
        , rank() over(order by py_timestamp desc) as rnk
    from {{source('spectrum', 'lnd_xls_consolidado_receitas')}}
    /*where 1=1
    {{ incremental_partition_where() }}*/
)
select origem
    , codigo_cc
    , codigo_categoria
    , centro_de_custo
    , coalesce({{ normalize_null_values('categoria', '') }}, 'Sem Info') as categoria
    , fornecedor
    , projeto
    , {{ normalize_null_values('filial', '') }} as filial
    , case
        when valor ilike '%E-%' then 0
        else {{ normalize_null_values('valor', 'float') }}
    end as valor
    , {{ normalize_null_values('competencia', 'date') }} as competencia
    , py_timestamp
from cte_table
where rnk = 1