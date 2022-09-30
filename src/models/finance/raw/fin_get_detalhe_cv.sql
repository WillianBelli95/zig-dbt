{{
	config(
        enabled=true,
		materialized='incremental',
		unique_key="id",
        tags=["concil"]
	)
}}

{% set table_id = "md5(nsu_adquirente::text || numero_cartao || (substring(dt_transacao, 5, 4) + '-' + substring(dt_transacao, 3, 2) + '-' + substring(dt_transacao, 1, 2) + ' ' + substring(hora_transacao, 1, 2) + ':' + substring(hora_transacao, 3, 2) + ':' + substring(hora_transacao, 5, 2)))" %}

with cte_table as (
	select {{ table_id }} as id
		, tipo_registro
		, cod_ec
		, num_rv
		, nsu_adquirente
		, (substring(dt_transacao, 5, 4) + '-' + substring(dt_transacao, 3, 2) + '-' + substring(dt_transacao, 1, 2) + ' ' + substring(hora_transacao, 1, 2) + ':' + substring(hora_transacao, 3, 2) + ':' + substring(hora_transacao, 5, 2))::datetime as dt_transacao
		--, hora_transacao
		, numero_cartao
		, valor_transacao::float / 100::float as valor_transacao
		, valor_saque::float / 100::float as valor_saque
		, valor_taxa_embarque::float / 100::float as valor_taxa_embarque
		, numero_parcelas::int as numero_parcelas
		, numero_parcela_cv::int as numero_parcela_cv
		, valor_parcela::float / 100::float as valor_parcela
		, (substring(dt_pagamento, 5, 4) + '-' + substring(dt_pagamento, 3, 2) + '-' + substring(dt_pagamento, 1, 2))::date as dt_pagamento
		, cod_autorizacao
		, forma_captura
		, status_transacao
		, cod_ec_centralizador_pagamento
		, cod_terminal
		, moeda
		, origem_emissor_cartao
		, sinal_transacao
		, carteira_digital
		, valor_comissao_venda::float / 100::float as valor_comissao_venda
		--, id_tipo_proximo_conteudo_1
		--, conteudo_dinamico_1
		--, id_tipo_proximo_conteudo_2
		, info_extras_ecommerce
		--, reservado
		, tid
		, order_id
	{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'charge_id') > 0 %}
		, charge_id
	{% else %}
		, '' as charge_id
	{% endif %}
	{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'num_cobranca_recorrente') > 0 %}
		, num_cobranca_recorrente
	{% else %}
		, '' as num_cobranca_recorrente
	{% endif %}
		--, brancos_02
		, ec::bigint as ec
		, (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date as dt_ref
		, row_number() over(partition by {{ table_id }} order by (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date desc) rnk
	from {{source('spectrum','lnd_get_file_type_2')}}
	where 1=1
	{%- if is_incremental() %}
        {%- if get_start_run_hour() == 0 %}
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
        {%- else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {%- endif %}
    {%- endif %}
)
select *
from cte_table
where rnk = 1
