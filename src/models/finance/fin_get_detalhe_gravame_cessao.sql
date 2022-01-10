{{
	config(
        enabled=false
	)
}}

select tipo_registro
	, cod_ec
	, dt_operacao
	, dt_credito_operacao
	, num_operacao
	, tipo_operacao
	, valor_bruto_total_operacao
	, valor_bruto_operacao_adquirencia
	, valor_custo_operacao
	, valor_liquido_operacao
	, taxa_mensal_operacao
	, tipo_conta_ec
	, banco_domicilio_bancario
	, agencia_domicilio_bancario
	, conta_domicilio_bancario
	, canal_operacao
	, tipo_movimento
	, tipo_participante
	, id_participante
	, tipo_documento_participante
	, cnpj_cpf_participante
	, tipo_conta_participante
	, banco_participante
	, agencia_participante
	, conta_participante
	, cod_ec_centralizador_pagamento
	, reservado
    , ec
    , dt_ref
from {{source('spectrum','lnd_get_file_type_5')}}