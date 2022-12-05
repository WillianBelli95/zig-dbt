{{
	config(
		materialized="incremental",
        unique_id="codigo",
		tags=["hourly"]
	)
}}

with cte_table as (
    select
        codigo,
        equipamento,
        categoria,
        propriedade,
        "desconsiderar?",
        valor_unitário,
        coalesce(py_timestamp, dms_timestamp) as py_timestamp,
        row_number() over(partition by codigo order by coalesce(py_timestamp, dms_timestamp) desc) as rnk
    from {{source('spectrum','lnd_xls_inventario_equipamentos')}}
    where 1=1
    {{ incremental_partition_where() }}
)
, cte_final as (
    select
        *,
        row_number() over(partition by codigo order by py_timestamp) as rnk2
    from cte_table
    where rnk = 1
)
select *
from cte_final
where rnk2 = 1
