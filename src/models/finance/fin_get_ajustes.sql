{{
	config(
        enabled=false
	)
}}

select tipo_registro
	, cod_ec
	, num_rv_ajustado
	, dt_rv
	, dt_pagamento_rv
	, id_ajuste
	, brancos
	, sinal_ajuste
	, valor_ajuste
	, motivo_ajuste
	, dt_carta
	, num_cartao
	, num_rv_original
	, nsu_adquirente
	, dt_transacao_original
	, id_tipo_pagamento
	, num_terminal
	, dt_pagamento
	, moeda
	, valor_comissao_venda
	, id_tipo_proximo_conteudo
	, conteudo_dinamico
	, TID
	, brancos_01
	, ORDER_ID
	, brancos_02
	, descricao_ajuste
	, brancos_03
	, reservado
    , ec
    , dt_ref
from {{source('spectrum','lnd_get_file_type_3')}}