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
    {% if is_incremental() -%}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
    {% endif -%}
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
