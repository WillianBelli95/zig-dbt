{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="transacao_id"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by transacao_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_transacao')}}
    where 1=1
    {% if is_incremental() %}
        and py_timestamp > ( select max(py_timestamp) from {{this}} )
        {% if get_start_run_hour() == 0 %}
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
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select codigoevento::float::int as codigoevento
    , case codsessao
        when 'None' then null
        when 'nan' then null
        when 'NaT' then null
        else codsessao::float::int end as "codigosessao"
    , transacao_id::float::int as transacao_id
    , data_realizacao::datetime as data_realizacao
    , data_cadastro::datetime as data_cadastro
    , tipo_operacao
    , operacao
    , forma_pagamento
    , terminal
    , cartao
    , operador
    , numero_mesa::float::int as numero_mesa
    , pontovenda_id
    , id_pdv
    , nome_ponto
    , modalidade_ponto_de_venda
    , valor::float as valor
    , bonus::float as bonus
    , taxa_ativacao::float as taxa_ativacao
    , gorjeta::float as gorjeta
    , saldo_anterior::float as saldo_anterior
    , saldo_atual::float as saldo_atual
    , "status"
    , case pessoa_id
        when 'None' then null
        when 'nan' then null
        when 'NaT' then null
        else pessoa_id::float::int end as "pessoa_id"
    , py_timestamp
from cte_table
where rnk = 1
