{{
	config(
		materialized="incremental",
        unique_key="id",
        enabled=false
	)
}}

{% set table_id = 'md5(nome_evento || origem)' %}

with cte_table as (
    select *
        , {{table_id}} as id
        , rank() over(partition by origem order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_xls_pipe_eventos_novo')}}
    where 1=1
    {{ incremental_partition_where() }}
    and nome_evento <> ''
)
select *
from cte_table
where rnk = 1