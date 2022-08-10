{{
	config(
		materialized="table"
	)
}}

with cte_table as (
	select *
		, rank() over(partition by archive order by "read" desc) as rnk
	from {{source('spectrum','lnd_xls_pagamento_equipe_campo')}}
)
select *
from cte_table
where rnk = 1