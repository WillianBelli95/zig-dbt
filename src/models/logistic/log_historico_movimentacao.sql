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
select translate(upper(trim(codigo)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, null
	, case
		when origem ilike 'casa %' then translate(upper(trim(substring(origem, 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when origem ilike 'evento %' then translate(upper(trim(substring(origem, 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim(origem)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end
	, case
		when destino ilike 'casa %' then translate(upper(trim(substring(destino, 5))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		when destino ilike 'evento %' then translate(upper(trim(substring(destino, 7))), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
		else translate(upper(trim(destino)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end
	, translate(upper(trim(
		case
			when split_part(upper(trim(destino)), ' ', 1) = 'ESTOQUE' then 'ESTOQUE'
			when split_part(upper(trim(destino)), ' ', 1) = 'INTERNO' then 'INTERNO'
			when split_part(upper(trim(destino)), ' ', 1) = 'EVENTO' then 'EVENTO'
			when split_part(upper(trim(destino)), ' ', 1) = 'CASA' then 'CASA'
			when translate(upper(trim(tipo_movimento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') = 'INTERNO' then 'INTERNO'
			else 'CASA' end
	)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, translate(upper(trim(tipo_movimento)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, translate(upper(trim("source")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, coalesce(qtd, 1)
	, data_ref
	, 'estoque_antigo' as "file_type"
from {{ref('log_xls_movimentacao_estoque')}}
union all
select translate(upper(trim(sn)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, null
	, null
	, translate(upper(trim("local")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, case
		when tipo_local is null then split_part(upper(trim("local")), ' ', 1)
		else translate(upper(trim(tipo_local)), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC') end
	, null
	, translate(upper(trim("source")), 'ÁÉÍÓÚÀÈÌÒÙÄËÏÖÜÂÊÎÔÛÃÕÑÇ', 'AEIOUAEIOUAEIOUAEIOUAONC')
	, 1
	, data_ref
	, 'estoque_antigo' as "file_type"
from {{ref('log_xls_movimentacao_terminais')}}