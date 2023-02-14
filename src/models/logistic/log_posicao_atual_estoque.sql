{{
    config(
        materialized="table",
        enabled=true
    )
}}

with cte_table as (
    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "destino" end as destino
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "destino_id" end as destino_id
        , "destino" as destino_original
        , polo
        , tipo_local
        , qtd
        , data_registro
        , file_name
        , case when tipo_local = 'TRANSFERÊNCIA POLO' and data_registro::date < '2022-11-01'::date then 'desconsiderar'
        else 'considerar' end as "filter"
    from {{ref('log_historico_movimentacao')}}
    where 1=1
        and unitario
        and rnk = 1

    union all

    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "destino" end as destino
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "destino_id" end as destino_id
        , "destino" as destino_original
        , polo
        , tipo_local
        , qtd
        , data_registro
        , null
        , case when tipo_local = 'TRANSFERÊNCIA POLO' and data_registro::date < '2022-11-01'::date then 'desconsiderar'
       else 'considerar' end as "filter"
    from {{ref('log_historico_movimentacao')}}
    where 1=1
        and not unitario

    union all

    select codigo
        , modelo
        , equipamento
        , categoria
        , propriedade
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "origem" end as destino
        , case when origem ilike 'estoque%' and destino ilike 'estoque%' and tipo_local = 'TRANSFERÊNCIA POLO' then 'TRANSFERENCIA'
        else "origem_id" end as destino_id
        , "origem" as destino_original
        , polo
        , tipo_local
        , -qtd
        , data_registro
        , null
        , case when tipo_local = 'TRANSFERÊNCIA POLO' and data_registro::date < '2022-11-01'::date then 'desconsiderar'
        else 'considerar' end as "filter"
    from {{ref('log_historico_movimentacao')}}
    where 1=1
        and not unitario
        and origem_id not ilike '%carga_inicial%'
        
)
select codigo
    , modelo
    , equipamento
    , categoria
    , propriedade
    , destino as "local"
    , cte_table.polo
    /*, case when upper(tipo_local) in ('CASA', 'EVENTO', 'SALTAS & TAPAS') and clientes."system" = 'Produto Z' and clientes.place_type = 'Casa' and clientes.transaction_min is not null then 'CASA'
           when upper(tipo_local) in ('CASA', 'EVENTO', 'SALTAS & TAPAS') and clientes."system" = 'Produto Z' and clientes.place_type = 'Evento' and clientes.transaction_min is not null then 'EVENTO'
           when upper(tipo_local) in ('CASA', 'EVENTO', 'SALTAS & TAPAS') and clientes."system" = 'Produto N' and upper(clientes.place_type) in ('EVENTO', 'OUTROS', 'FESTIVAL', 'FEIRAS', 'ESPORTIVO') and clientes.transaction_min is not null then 'EVENTO'
           when upper(tipo_local) in ('CASA', 'EVENTO', 'SALTAS & TAPAS') and clientes."system" = 'Produto N' and upper(clientes.place_type) not in ('EVENTO', 'OUTROS', 'FESTIVAL', 'FEIRAS', 'ESPORTIVO') and clientes.transaction_min is not null then 'CASA'
        else upper(tipo_local) end tipo_local*/
    , case
       -- when tipo_local ilike '%PERDA%' then 'PERDA'
       -- when tipo_local ilike '%manuten%' then 'MANUTENÇÃO'
        when tipo_local not in ('EVENTO', 'CASA', 'ESTOQUE') then tipo_local
        when destino ilike 'estoque%' then 'ESTOQUE'
        when clientes.place_type in ('Casa', 'Beach Club', 'Bar', 'Hotel', 'Casa Fixa') then 'CASA'
        when clientes.place_type not in ('Casa', 'Beach Club', 'Bar', 'Hotel', 'Casa Fixa') then 'EVENTO'
        else tipo_local
    end as tipo_local
    , case when destino = 'TRANSFERENCIA' then destino_original
           else 'NAO SE APLICA' end as "Em_Transferencia_Para"
    , sum(qtd) as total
    , max(data_registro) as ultimo_registro
    , max(file_name) as ultimo_arquivo
    , clientes.place_id
from cte_table
    left join {{ref('clientes')}}
on cte_table.destino_id = clientes.place_id
where "filter" = 'considerar'
group by
    1,2,3,4,5,6,7,8,9,
    13