{{
	config(
		materialized="table",
        enabled=true
	)
}}

with cte_table as (
    select max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_controle_contratos')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select original_table.polo
    , original_table.tipo
    , original_table.nome
    , original_table.status
    , original_table.comercial_responsavel
    , original_table.categoria
    , original_table.endereco
    , original_table.cidade
    , original_table.estado
    , original_table.pre_pos
    , original_table.contrato_status
    , {{ normalize_null_values('data_de_assinatura', 'date') }} as data_de_assinatura
    , {{ normalize_null_values('vigencia_meses', 'int') }} as vigencia_meses
    , original_table.aditivo
    , original_table.obs
    , original_table.py_timestamp
from {{source('spectrum','lnd_xls_controle_contratos')}} as original_table
where original_table.py_timestamp = (select py_timestamp from cte_table)
