{{
	config(
		materialized="incremental",
		unique_key="id"
	)
}}

{% set schema_name = 'spectrum' %}
{% set table_name = 'lnd_rds_deals' %}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) rnk
    from {{source(schema_name, table_name)}} deals
    where 1=1
    {{ incremental_partition_where() }}
)
select *
from cte_table
where rnk = 1