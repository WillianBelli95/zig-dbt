{{
	config(
		materialized="incremental",
        unique_key="dms_id",
		tags=["hourly"],
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_eventos_com_faturamento')}}
    where 1=1
    {{ incremental_partition_where() }}
)
select *
from cte_table
where rnk = 1
