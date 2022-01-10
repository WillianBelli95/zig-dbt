{{
	config(
        enabled=false
	)
}}

select tipo_registro
    , cod_ec
    , dt_operacao
    , dt_credito
    , num_operacao
    , valor_bruto_antecipacao
    , valor_taxa_antecipacao
    , valor_liquido_antecipacao
    , taxa_mes_operacao
    , cod_ec_centralizador_pagamento
    , banco_domicilio_bancario
    , agencia_domicilio_bancario
    , conta_corrente
    , canal_antecipacao
    , indicador_tipo_pagamento
    , metadado_1
    , conta_para_pagamento
    , reservado
    , ec
    , dt_ref
from {{source('spectrum','lnd_get_file_type_4')}}