{{
	config(
		materialized="table",
		tags=["daily"],
		enabled=false
	)
}}

select codigo
	, equipamento
	, categoria
	, case chip_operadora when '' then null else chip_operadora end as chip_operadora
	, case chip_numero when '' then null else chip_numero end as chip_numero
	, case quantidade
        when '' then null
        else quantidade::float::int end as quantidade
	, case 
		when position('/' in valor_da_compra) > 0 then null::float
		else replace(replace(valor_da_compra, 'R$', ''), ',', '.')::float
	end as valor_da_compra
	, valor_final::float as valor_final
	, origem
	, filial
	, tipo_do_local
	, localizacao
	, '2021-08-01'::date as data_do_registro
	, responsavel
from {{source('spectrum','lnd_xls_movimentacao_estoque_backup')}}
