{{
	config(
        enabled=false
	)
}}

select tipo_registro
    , cod_ec
    , cod_produto
    , forma_captura
    , numero_rv
    , dt_rv
    , dt_pagamento_rv
    , banco
    , agencia
    , conta_corrente
    , numero_cv_aceitos
    , numero_cv_rejeitados
    , valor_bruto
    , valor_liquido
    , valor_tarefa
    , valor_taxa_desconto
    , valor_rejeitado
    , valor_credito
    , valor_encargos
    , indicador_tipo_pagamento
    , numero_parcela_rv
    , qtd_parcelas_rv
    , cod_ec_centralizador_pagamento
    , num_operacao_antecipacao
    , dt_vencimento_original_rv_antecipado
    , custo_operacao
    , valor_liquido_rv_antecipado
    , numero_controle_operacao_cobranca
    , valor_liquido_cobranca
    , id_compensacao
    , moeda
    , id_baixa_cobranca_servico_externa
    , sinal_transacao
    , metadado
    , conta_para_pagamento
    , reservado
    , ec::int as ec
    , (substring(dt_ref,1,4)+'-'+substring(dt_ref,5,2)+'-'+substring(dt_ref,7,2))::date as dt_ref
from {{source('spectrum','lnd_get_file_type_1')}}