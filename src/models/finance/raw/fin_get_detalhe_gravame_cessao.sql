{{
	config(
        enabled=true
	)
}}

select tipo_registro
	, cod_ec
	, case dt_operacao
    	when '00000000' then null::date
    	when '' then null::date
    	else (substring(dt_operacao, 5, 4) + '-' + substring(dt_operacao, 3, 2) + '-' + substring(dt_operacao, 1, 2))::date end as dt_operacao
	, case dt_credito_operacao
    	when '00000000' then null::date
    	when '' then null::date
    	else (substring(dt_credito_operacao, 5, 4) + '-' + substring(dt_credito_operacao, 3, 2) + '-' + substring(dt_credito_operacao, 1, 2))::date end as dt_credito_operacao
	, num_operacao
	, tipo_operacao
	, valor_bruto_total_operacao::float / 100::float as valor_bruto_total_operacao
	, valor_bruto_operacao_adquirencia::float / 100::float as valor_bruto_operacao_adquirencia
	, valor_custo_operacao::float / 100::float as valor_custo_operacao
	, valor_liquido_operacao::float / 100::float as valor_liquido_operacao
	, taxa_mensal_operacao::float / 100::float as taxa_mensal_operacao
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
	--, reservado
    , ec::bigint as ec
    , (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date as dt_ref
from {{source('spectrum','lnd_get_file_type_5')}}
/*where 1=1
    {{ incremental_partition_where() }}*/