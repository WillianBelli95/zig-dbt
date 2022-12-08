{{
	config(
        enabled=true,
        tags=['concil']
	)
}}

select tipo_registro
    , cod_ec
    , cod_produto
    , forma_captura
    , numero_rv
    , (substring(dt_rv, 5, 4)+'-'+substring(dt_rv, 3, 2)+'-'+substring(dt_rv, 1, 2))::date as dt_rv
    , (substring(dt_pagamento_rv, 5, 4)+'-'+substring(dt_pagamento_rv, 3, 2)+'-'+substring(dt_pagamento_rv, 1, 2))::date as dt_pagamento_rv
    , banco
    , agencia
    , conta_corrente
    , numero_cv_aceitos::bigint as numero_cv_aceitos
    , numero_cv_rejeitados::bigint as numero_cv_rejeitados
    , valor_bruto::float/100::float as valor_bruto
    , valor_liquido::float/100::float as valor_liquido
    , valor_tarefa::float/100::float as valor_tarefa
    , valor_taxa_desconto::float/100::float as valor_taxa_desconto
    , valor_rejeitado::float/100::float as valor_rejeitado
    , valor_credito::float/100::float as valor_credito
    , valor_encargos::float/100::float as valor_encargos
    , indicador_tipo_pagamento
    , numero_parcela_rv::int as numero_parcela_rv
    , qtd_parcelas_rv::int as qtd_parcelas_rv
    , case cod_ec_centralizador_pagamento when '000000000000000' then null::bigint else cod_ec_centralizador_pagamento::bigint end as cod_ec_centralizador_pagamento
    , case num_operacao_antecipacao when '000000000000000' then null::bigint else num_operacao_antecipacao::bigint end as num_operacao_antecipacao
    , case dt_vencimento_original_rv_antecipado when '00000000' then null::date else (substring(dt_vencimento_original_rv_antecipado, 5, 4)+'-'+substring(dt_vencimento_original_rv_antecipado, 3, 2)+'-'+substring(dt_vencimento_original_rv_antecipado, 1, 2))::date end as dt_vencimento_original_rv_antecipado
    , custo_operacao::float/100::float as custo_operacao
    , valor_liquido_rv_antecipado::float/100::float as valor_liquido_rv_antecipado
    , numero_controle_operacao_cobranca
    , valor_liquido_cobranca::float/100::float as valor_liquido_cobranca
    , id_compensacao::bigint as id_compensacao
    , moeda
    , id_baixa_cobranca_servico_externa
    , sinal_transacao
    , metadado
    , conta_para_pagamento
    --, reservado
    , ec::bigint as ec
    , (substring(dt_ref,1,4)+'-'+substring(dt_ref,5,2)+'-'+substring(dt_ref,7,2))::date as dt_ref
from {{source('spectrum','lnd_get_file_type_1')}}
/*where 1=1
    {{ incremental_partition_where() }}*/