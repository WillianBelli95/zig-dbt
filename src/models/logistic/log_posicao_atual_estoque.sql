{{
    config(
        tags=["hourly"],
        enabled=false
    )
}}

with cte_table as (
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , destino
        , polo
        , tipo_local
        , qtd
        , data_registro
        , file_name
    from {{ref('log_historico_movimentacao_registro')}}
    where 
        (
            categoria in (
                'POS', 'SMART POS', 'INTEGRADA', 'KIT RASPBERRY', 'PDV', 'TABLET', 'TANCA', 'TOTEM ACRILICO', 'TOTEM METAL', 'SMART'
            )
            or 
            equipamento in ('PDV')
        )
        and rnk = 1
    union all
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , destino
        , polo
        , tipo_local
        , qtd
        , data_registro
        , null
    from {{ref('log_historico_movimentacao_registro')}}
    where
        categoria not in (
            'POS', 'SMART POS', 'INTEGRADA', 'KIT RASPBERRY', 'PDV', 'TABLET', 'TANCA', 'TOTEM ACRILICO', 'TOTEM METAL', 'SMART'
        )
        and equipamento not in ('PDV')
    union all
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , origem
        , polo
        , tipo_local
        , -qtd
        , data_registro
        , null
    from {{ref('log_historico_movimentacao_registro')}}
    where categoria not in (
            'POS', 'SMART POS', 'INTEGRADA', 'KIT RASPBERRY', 'PDV', 'TABLET', 'TANCA', 'TOTEM ACRILICO', 'TOTEM METAL', 'SMART'
        )
        and equipamento not in ('PDV')
        and origem <> 'CARGA INICIAL'
)
select codigo
    , modelo
    , equipamento
    , categoria
    , propriedade
    , destino as "local"
    , polo
    , tipo_local
    , sum(qtd) as total
    , max(data_registro) as ultimo_registro
    , max(file_name) as ultimo_arquivo
from cte_table
group by 1,2,3,4,5,6,7,8