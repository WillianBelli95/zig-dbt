{{
	config(
		materialized="table",
		enabled=false
	)
}}

with cte_table as (
	select *
		, rank() over(partition by archive order by "read" desc) as rnk
	from {{source('spectrum','lnd_xls_planejamento_operacoes')}}
	where 1=1
    {{ incremental_partition_where() }}
	and evento <> 'null'
)
select *
from cte_table
where rnk = 1