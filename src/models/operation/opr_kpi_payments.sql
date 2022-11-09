{{
	config(
		tags=["daily"]
	)
}}

with cte_table as (
select 
				regexp_replace(translate(upper(trim(nome_do_prestador)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC'), '([^a-Z ()])', '', 1, 'ip') as nome_do_prestador
		, case when pix ilike '%@%' then pix::text
			   else regexp_replace(pix, '([^0-9])', '', 1, 'ip')::text
		  end as "pix"
		, pix as "pix original"
		, case when upper(produto) in ('ESCRITORIO') then upper(produto) ||' '|| upper(opr_xls_pagamento_equipe_campo.mes)
			   else codigo_evento end as codigo_evento
		, case when translate(upper(trim(evento_or_place)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('ESCRITORIO') then translate(upper(trim(evento_or_place)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') ||' '|| upper(opr_xls_pagamento_equipe_campo.mes)
				else translate(upper(trim(evento_or_place)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as event_or_place
		, translate(upper(trim(organizacao)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as organization
		, case when upper(produto) in ('ZIGPAY', 'PRODUTO Z') then 'PRODUTO Z'
			   when upper(produto) in ('NETPDV', 'PRODUTO N') then 'PRODUTO N'
			   when upper(produto) in ('ESCRITORIO') then 'SETUP'
			   when upper(produto) in ('NULL') then null
			   else 'ERRO PREENCHIMENTO' end as produto
		, produto as produto_original
		, case when upper(trim(polo)) in ('AM', 'BA', 'CE', 'DF', 'GO', 'MG', 'PE', 'PR', 'RAO', 'RJ', 'RS', 'SC', 'SP') then upper(trim(polo))
			  else 'SEM INFO' end as polo
		, polo as "polo original"
		, data_evento
		, hr_de_chegada
		, hr_de_saida
		, ttl_de_horas
		, case when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('DIARIA SETUP', 'DIARIA SUPERVISOR', 'DIARIA SUPERVISOR COM EXTRA', 'DIARIA TECNICO', 'DIARIA TECNICO COM EXTRA',
'DIARIA TRAINEE', 'DIARIA VIAGEM', 'HOSTESS', 'MAO_DE_OBRA', 'DIARIA HEAD', 'DIARIA HEAD COM EXTRA', 'DIARIA COORDENADOR') then 'EQUIPE DE CAMPO'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('ALIMENTACAO', 'JANTAR') then 'ALIMENTACAO' 
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('LOGISTICA') then 'LOGISTICA'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('TRANSPORTE', 'UBER') then 'TRANSPORTE'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('FRETE') then 'FRETE'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('HOSPEDAGEM') then 'HOSPEDAGEM'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('AJUSTE') then 'AJUSTE'
				else 'ERRO DE PREENCHIMENTO' end as "CATEGORIA_DESPESA"
		, case when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('DIARIA SETUP', 'DIARIA SUPERVISOR', 'DIARIA SUPERVISOR COM EXTRA', 'DIARIA TECNICO', 'DIARIA TECNICO COM EXTRA',
'DIARIA TRAINEE', 'DIARIA VIAGEM', 'HOSTESS') then translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
			   else translate(upper(trim(descricao)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as "DESCRICAO_DESPESA"
		, case when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('DIARIA SUPERVISOR COM EXTRA', 'DIARIA TECNICO COM EXTRA') then 'DIARIAS EXTRAS'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('DIARIA SETUP', 'DIARIA SUPERVISOR', 'DIARIA TECNICO',
'DIARIA TRAINEE', 'DIARIA VIAGEM', 'HOSTESS') then translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('ALIMENTACAO') then 'ALIMENTACAO' 
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('LOGISTICA') then 'LOGISTICA'
				when translate(upper(trim(categoria_despesa)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('AJUSTE') then 'AJUSTE'
				else 'ERRO DE PREENCHIMENTO' end as "SUB_CATEGORIA"
		,case when translate(upper(trim(pagador)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('NET+ZIG', 'ZIG+NET', 'ZIG') then 'ZIG'
			  when translate(upper(trim(pagador)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') in ('CLIENTE') then 'CLIENTE'
			  when translate(upper(trim(pagador)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') is null then 'SEM INFO'
			  else 'OUTROS' end as pagador
		, translate(upper(trim(pagador)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as pagador_original
		, valor
		, opr_xls_pagamento_equipe_campo.ano
		, opr_xls_pagamento_equipe_campo.mes
		, case when opr_xls_pagamento_equipe_campo.semana ilike 'SEMANA%' then upper(opr_xls_pagamento_equipe_campo.semana)
			   when opr_xls_pagamento_equipe_campo.semana ilike 'CLT%' then 'SEMANA'||' '||calendario.semana
			   else null
		  end as "SEMANA"
		, case when opr_xls_pagamento_equipe_campo.semana in ('CLT') then 'CLT/PJ'
			   else 'FREELA' end as "Tipo_Contrato"
from {{ref('opr_xls_pagamento_equipe_campo')}}
join {{ref('calendario')}} on calendario.date = opr_xls_pagamento_equipe_campo.data_evento
where opr_xls_pagamento_equipe_campo.ano >= 2022
and nome_do_prestador not ilike 'null'
)
select
	nome_do_prestador
	, pix
	, "pix original"
	, codigo_evento
	, event_or_place
	, organization
	, produto
	, produto_original
	, polo
	, "polo original"
	, data_evento
	, hr_de_chegada
	, hr_de_saida
	, ttl_de_horas
	, coalesce(nova_categorizacao, cte_table.categoria_despesa) as categoria_despesa
	, cte_table.descricao_despesa
	, sub_categoria
	, pagador
	, pagador_original
	, valor
	, cte_table.ano
	, cte_table.mes
	, cte_table.semana
	, tipo_contrato
from cte_table
left join {{ref('opr_csv_categories_logistic')}} on cte_table.categoria_despesa = opr_csv_categories_logistic.categoria_despesa
 and cte_table.descricao_despesa = opr_csv_categories_logistic.descricao_despesa
