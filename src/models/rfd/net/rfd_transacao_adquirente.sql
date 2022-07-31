{{
	config(
		materialized="incremental",
		unique_key="id",
        enabled=false
	)
}}

{% set table_id = "md5(transacao_id || operacao_terminal || codigo_autorizacao)"  %}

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
        , adquirente
        , numero_logico
        , numero_fisico
        , operacao_terminal
        , bandeira_do_cartao
        , tipo_de_operacao_terminal
        , nsu_terminal
        , codigo_autorizacao
        , documento
        , row_number() over(partition by transacao order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_transacao_adquirente')}}
    where operacao_terminal <> ''
        or bandeira_do_cartao <> ''
        or codigo_autorizacao <> ''
    {% if is_incremental() %}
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
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
