{{
	config(
		materialized="table"
	)
}}

select "data"::date as "data"
	, (left("data", 10) + ' ' + right(hora_completa, 8))::datetime as hora_completa
	, (left("data", 10) + ' ' + right(hora_fim, 8))::datetime as hora_fim
	, atracao
	, setor
	, palco
	, (left("data", 10) + ' ' + right(hora_inicio_prox_atracao, 8))::datetime as hora_inicio_prox_atracao
from {{source('spectrum','lnd_xls_lineup')}}
where 1=1
    {{ incremental_partition_where() }}
