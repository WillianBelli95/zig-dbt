{{
	config(
		materialized="table"
	)
}}

select replace(codigo, '\'', '') as codigo
	, replace(codigo_decimal, '\'', '') as codigo_decimal
	, setor
	, tipo
	, portao
	, "data"::date
	, (left("data", 10) + ' ' + right(hora, 8))::datetime as data_hora
	, equipamento
from {{source('spectrum','lnd_xls_connexus_acesso')}}
where 1=1
    {{ incremental_partition_where() }}