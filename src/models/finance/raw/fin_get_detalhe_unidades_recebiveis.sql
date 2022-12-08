{{
	config(
		enabled=false
	)
}}

select tipo_registro
	, cod_ec
	, case dt_operacao
    	when '00000000' then null::date
    	when '' then null::date
    	else (substring(dt_operacao, 5, 4) + '-' + substring(dt_operacao, 3, 2) + '-' + substring(dt_operacao, 1, 2))::date end as dt_operacao
	, num_operacao
	, tipo_operacao
	, chave_ur
	, cod_produto
	, case dt_operacao
    	when '00000000' then null::date
    	when '' then null::date
    	else (substring(dt_vencimento_ur, 5, 4) + '-' + substring(dt_vencimento_ur, 3, 2) + '-' + substring(dt_vencimento_ur, 1, 2))::date end as dt_vencimento_ur
	, valor_bruto_total_ur::float / 100::float as valor_bruto_total_ur
	, valor_bruto_ur_adquirencia::float / 100::float as valor_bruto_ur_adquirencia
	, valor_custo_ur::float / 100::float as valor_custo_ur
	, valor_liquido_ur::float / 100::float as valor_liquido_ur
	, tipo_conta_ec
	, banco_domicilio_bancario
	, agencia_domicilio_bancario
	, conta_domicilio_bancario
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
    , ec
    , dt_ref
from {{source('spectrum','lnd_get_file_type_6')}}
/*where 1=1
    {{ incremental_partition_where() }}*/