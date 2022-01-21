{{
	config(
        enabled=false,
		materialized="incremental",
		unique_key="id"
	)
}}

{% set table_id = "md5(transacao_id::text || coalesce(id_produto,'')::text)"  %}

with cte_table as (
    select distinct {{ table_id }} as id
        , intcodigocliente
        , transacao_id as transacao
        , data_realizacao
        , data_cadastro
        , hora
        , operacao
        , terminal
        , cartao
        , forma_pagamento as forma_de_pagamento
        , operador
        , numero_mesa
        , id_pdv
        , nome_ponto
        , modalidade_ponto_de_venda
        , tipo_operacao as tipo_de_operacao
        , "status"
        , id_produto
        , categoria_produto
        , produto
        , qtd
        , valor_unitario
        , valor_total
        , bonus
        , taxa_ativacao
        , gorjeta
        , saldo_anterior
        , saldo_atual
        , documento
        , row_number() over(partition by {{ table_id }} order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_transacao_produto')}}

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
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
