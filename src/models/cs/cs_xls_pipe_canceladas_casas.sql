{{
	config(
		materialized="table"
	)
}}

with cte_table as (
    select *
        , rank() over(partition by origem order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_xls_pipe_canceladas_cs')}}
    where nome_da_casa <> ''
)
select *
from cte_table
where rnk = 1