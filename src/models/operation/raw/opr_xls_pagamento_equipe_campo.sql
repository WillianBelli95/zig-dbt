{{
	config(
		materialized="table"
	)
}}

with cte_table as (
	select *
		, rank() over(partition by archive order by "read" desc) as rnk
	from {{source('spectrum','lnd_xls_pagamento_equipe_campo')}}
)
select
	case
		when position('/' in data_envio) > 0
			then right('20' || split_part(data_envio, '/', 3), 4) || '-' || right('0' || split_part(data_envio, '/', 2), 2) || '-' || right('0' || split_part(data_envio, '/', 1), 2)
		when position('.' in data_envio) > 0
			then null
		when data_envio ilike '%null%'
			then null
		else {{ normalize_null_values('data_envio', '') }}
	end::date as data_envio
	, nome_do_prestador
	, pix
	, codigo_do_evento as codigo_evento
	, evento_place  as evento_or_place
	, cliente_organizacao as organizacao
	, produto
	, polo
	, case
		when position('/' in data_evento) > 0
			then right('20' || split_part(data_evento, '/', 3), 4) || '-' || right('0' || split_part(data_evento, '/', 2), 2) || '-' || right('0' || split_part(data_evento, '/', 1), 2)
		when position('.' in data_evento) > 0
			then null
		when data_evento ilike '%null%'
			then null
		else {{ normalize_null_values('data_evento', '') }}
	end::date as data_evento
	, nullif(replace(replace(upper(hr_de_chegada), 'X', ''), 'NULL', ''), '') as hr_de_chegada
	, nullif(replace(replace(upper(hr_de_saida), 'X', ''), 'NULL', ''), '') as hr_de_saida
	, nullif(replace(replace(upper(ttl_de_horas), 'X', ''), 'NULL', ''), '') as ttl_de_horas
	, categoria_despesa
	, descricao as descricao
	, nullif(replace(pagador, 'null', ''), '') as pagador
	, {{normalize_null_values('valor', 'float') }} as valor
	, ano
	, regexp_replace(mes, '[^a-Z]', '', 1, 'ip') as mes
	, semana
	, archive as file_name
	, "read" as py_timestamp
from cte_table
where rnk = 1