{{
	config(
		materialized="table"
	)
}}

with cte_table as (
    select *
        , rank() over(partition by origem order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_xls_pipe_canceladas_cs')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select nome
    , tipo
    , polo
    , "status"
    , motivo_saida
    , case
        when position('/' in saida) > 0 and len(split_part(saida, '/', 3)) < 4 then ('20' || split_part(saida, '/', 3) || '-' || split_part(saida, '/', 2) || '-' + split_part(saida, '/', 1))::date
        when position('/' in saida) > 0 and len(split_part(saida, '/', 2)) < 2 then (split_part(saida, '/', 3) || '-0' || split_part(saida, '/', 2) || '-' + split_part(saida, '/', 1))::date
        when position('/' in saida) > 0 then (split_part(saida, '/', 3) || '-' || split_part(saida, '/', 2) || '-' + split_part(saida, '/', 1))::date
        else {{ normalize_null_values('saida', 'date') }}
    end as saida
    , py_timestamp
from cte_table
where rnk = 1