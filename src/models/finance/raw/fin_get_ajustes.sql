{{
	config(
		materialized="incremental",
		unique_key = 'id_ajuste',
        enabled=true
	)
}}

with cte_table as (
	select *
		, row_number() over(
			partition by id_ajuste
			order by coalesce(dms_timestmp, (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date) desc
		) as rnk
	from {{source('spectrum','lnd_get_file_type_3')}}
	where 1=1
	{%- if is_incremental() %}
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
    {%- endif %}
)
select id::text as id
	, tipo_registro
	, cod_ec
	, num_rv_ajustado
	, (substring(dt_rv, 5, 4) + '-' + substring(dt_rv, 3, 2) + '-' + substring(dt_rv, 1, 2))::date as dt_rv
	, (substring(dt_pagamento_rv, 5, 4) + '-' + substring(dt_pagamento_rv, 3, 2) + '-' + substring(dt_pagamento_rv, 1, 2))::date as dt_pagamento_rv
	, id_ajuste
	--, brancos
	, sinal_ajuste
	, valor_ajuste::float / 100::float as valor_ajuste
	, motivo_ajuste
	, case dt_carta
		when '00000000' then null::date
		else (substring(dt_rv, 5, 4) + '-' + substring(dt_rv, 3, 2) + '-' + substring(dt_rv, 1, 2))::date end as dt_carta
	, num_cartao
	, num_rv_original
	, nsu_adquirente
	, case dt_transacao_original when '00000000' then null::date else (substring(dt_transacao_original, 5, 4) + '-' + substring(dt_transacao_original, 3, 2) + '-' + substring(dt_transacao_original, 1, 2))::date end as dt_transacao_original
	, id_tipo_pagamento
	, num_terminal
	, case dt_pagamento
		when '00000000' then null::date
		when '' then null::date
		else (substring(dt_pagamento, 5, 4) + '-' + substring(dt_pagamento, 3, 2) + '-' + substring(dt_pagamento, 1, 2))::date end as dt_pagamento
	, moeda
	, valor_comissao_venda::float / 100::float as valor_comissao_venda
	, id_tipo_proximo_conteudo
	, conteudo_dinamico
	, TID
--	, brancos_01
	, ORDER_ID
--	, brancos_02
--	, descricao_ajuste
--	, brancos_03
--	, reservado
    , ec::bigint as ec
    , coalesce(dms_timestmp, (substring(dt_ref, 1, 4) + '-' + substring(dt_ref, 5, 2) + '-' + substring(dt_ref, 7, 2))::date) as dt_ref
from cte_table
where rnk = 1