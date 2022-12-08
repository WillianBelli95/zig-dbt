{{
	config(
        enabled=true,
		materialized="table"
	)
}}

{% set table_id = "md5(pessoa_id::text || transacao_id::text || vchtipo)" %}

with cte_table as (
    select *
        , {{ table_id }} as id
        , row_number() over(partition by {{ table_id }} order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_pessoaoptin')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select *
from cte_table
where rnk = 1
