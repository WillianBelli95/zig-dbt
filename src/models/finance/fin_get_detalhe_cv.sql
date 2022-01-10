{{
	config(
        enabled=false
	)
}}

select tipo_registro
    , cod_ec
    , num_rv
    , nsu_adquirente
    , dt_transacao
    , hora_transacao
    , numero_cartao
    , valor_transacao
    , valor_saque
    , valor_taxa_embarque
    , numero_parcelas
    , numero_parcela_cv
    , valor_parcela
    , dt_pagamento
    , cod_autorizacao
    , forma_captura
    , status_transacao
    , cod_ec_centralizador_pagamento
    , cod_terminal
    , moeda
    , origem_emissor_cartao
    , sinal_transacao
    , carteira_digital
    , valor_comissao_venda
    , id_tipo_proximo_conteudo_1
    , ORDER_ID
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'CHARGE_ID') > 0 %}
    , CHARGE_ID
{% else %}
    , '' as CHARGE_ID
{% endif %}
    , num_cobranca_recorrente
    , brancos_01
    , TID
    , brancos_02
    , num_cobranca_recorrente
    , brancos_03
    , soft_descriptor
    , id_tipo_proximo_conteudo_2
    , info_extras_ecommerce
    , reservado
    , ec
    , dt_ref
from {{source('spectrum','lnd_get_file_type_2')}}