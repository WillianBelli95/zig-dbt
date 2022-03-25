select upper(trim(codigo)) as codigo
	, tipo_equipamento
	, upper(trim(local_origem)) as local_origem
	, upper(trim(
		case local_destino when '' then local_origem else local_destino end
	)) as local_destino
	, upper(trim(
		case
			when tipo_local_destino = '' then 'ESTOQUE'
			else coalesce(tipo_local_destino, 'ESTOQUE') end
	)) as tipo_local
	, upper(trim(tipo_movimentacao)) as tipo_movimentacao
	, "source"
	, coalesce(qtd, 1) as qtd
	, data_da_ultima_movimentacao
from {{ref('log_xls_movimentacao_estoque_novo')}}
union all
select upper(trim(codigo))
	, null
	, upper(trim(origem))
	, upper(trim(destino))
	, upper(trim(
		case split_part(upper(trim(destino)), ' ', 1)
			when 'ESTOQUE' then 'ESTOQUE'
			when 'INTERNO' then 'INTERNO'
			else 'CASA' end
	))
	, upper(trim(tipo_movimento))
	, "source"
	, coalesce(qtd, 1)
	, data_ref
from {{ref('log_xls_movimentacao_estoque')}}
union all
select upper(trim(sn))
	, null
	, null
	, upper(trim("local"))
	, upper(trim(tipo_local))
	, null
	, "source"
	, 1
	, data_ref
from {{ref('log_xls_movimentacao_terminais')}}