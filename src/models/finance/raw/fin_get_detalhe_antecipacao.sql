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
    , case dt_operacao
    	when '00000000' then null::date
    	when '' then null::date
    	else (substring(dt_credito, 5, 4) + '-' + substring(dt_credito, 3, 2) + '-' + substring(dt_credito, 1, 2))::date end as dt_credito
    , num_operacao
    , valor_bruto_antecipacao::float / 100::float as valor_bruto_antecipacao
    , valor_taxa_antecipacao::float / 100::float as valor_taxa_antecipacao
    , valor_liquido_antecipacao::float / 100::float as valor_liquido_antecipacao
    , taxa_mes_operacao
    , cod_ec_centralizador_pagamento
    , banco_domicilio_bancario
    , agencia_domicilio_bancario
    , conta_corrente
    , canal_antecipacao
    , indicador_tipo_pagamento
    , metadado_1 as metadado
    , conta_para_pagamento
    , reservado
    , ec::bigint as ec
    , (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date as dt_ref
from {{source('spectrum','lnd_get_file_type_4')}}
/*where 1=1
    {{ incremental_partition_where() }}*/