{{
	config(
		materialized="table",
		enabled=false
	)
}}

select translate(upper(trim(codigo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
	, translate(upper(trim(tipo_equipamento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as tipo_equipamento
	, translate(upper(trim(local_origem)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as local_origem
	, translate(upper(trim(
		case local_destino when '' then local_origem else local_destino end
	)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as local_destino
	, translate(upper(trim(
		case
			when tipo_local_destino = '' then 'ESTOQUE'
			else coalesce(tipo_local_destino, 'ESTOQUE') end
	)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as tipo_local
	, translate(upper(trim(tipo_movimentacao)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as tipo_movimentacao
	, translate(upper(trim("source")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as "source"
	, coalesce(qtd, 1) as qtd
	, data_da_ultima_movimentacao
	, 'estoque_novo' as "file_type"
from {{ref('log_xls_movimentacao_estoque_novo')}}
union all
select translate(upper(trim(codigo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
	, null as tipo_equipamento
	, case
		when origem ilike 'casa %' then translate(upper(trim(substring(origem, 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when origem ilike 'evento %' then translate(upper(trim(substring(origem, 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim(origem)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as local_origem
	, case
		when destino ilike 'casa %' then translate(upper(trim(substring(destino, 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when destino ilike 'evento %' then translate(upper(trim(substring(destino, 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim(destino)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as local_destino
	, translate(upper(trim(
		case
			when split_part(upper(trim(destino)), ' ', 1) = 'ESTOQUE' then 'ESTOQUE'
			when split_part(upper(trim(destino)), ' ', 1) = 'INTERNO' then 'INTERNO'
			when split_part(upper(trim(destino)), ' ', 1) = 'EVENTO' then 'EVENTO'
			when split_part(upper(trim(destino)), ' ', 1) = 'CASA' then 'CASA'
			when translate(upper(trim(tipo_movimento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') = 'INTERNO' then 'INTERNO'
			else 'CASA' end
	)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as tipo_local
	, translate(upper(trim(tipo_movimento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as tipo_movimentacao
	, translate(upper(trim("source")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as "source"
	, coalesce(qtd, 1) as qtd
	, data_ref
	, 'estoque_antigo' as "file_type"
from {{ref('log_xls_movimentacao_estoque')}}
union all
select translate(upper(trim(sn)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
	, null as tipo_equipamento
	, null as local_origem
	, case
		when "local" ilike 'casa %' then translate(upper(trim(substring("local", 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when "local" ilike 'evento %' then translate(upper(trim(substring("local", 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim("local")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as local_destino
	, case
		when tipo_local is null then split_part(upper(trim("local")), ' ', 1)
		else translate(upper(trim(tipo_local)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as tipo_local
	, null as tipo_movimentacao
	, translate(upper(trim("source")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as "source"
	, 1 as qtd
	, data_ref
	, 'estoque_antigo' as "file_type"
from {{ref('log_xls_movimentacao_terminais')}}
union all
select translate(upper(trim(codigo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') as codigo
	, null as tipo_equipamento
	, null as local_origem
	, case
		when "localizacao" ilike 'casa %' then translate(upper(trim(substring("localizacao", 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when "localizacao" ilike 'evento %' then translate(upper(trim(substring("localizacao", 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim("localizacao")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as local_destino
	, case
		when tipo_do_local is null then split_part(upper(trim("localizacao")), ' ', 1)
		else translate(upper(trim(tipo_do_local)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end as tipo_local
	, null as tipo_movimentacao
	, 'FILIAL_' + filial as "source"
	, quantidade
	, data_do_registro
	, 'estoque_backup' as "file_type"
from {{ref('log_xls_movimentacao_estoque_backup')}}
