{{
	config(
		materialized="incremental",
        unique_key="id",
		tags=["daily"],
        enabled=false
	)
}}

{% set table_id = 'md5(source || sn::text)' %}

with cte_table as (
    select source
        , max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_terminais')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
    group by source
)
, cte_final_table as (
    select original_table.sn
        , original_table.polo
        , original_table.data
        , coalesce(original_table.tipo_local, original_table.tipo_local) as tipo_local
        , original_table.local
        , original_table.place_id
        , case 
            when original_table.data = 'nan' then null::datetime
            when original_table.data = 'None' then null::datetime
            when original_table.data = 'NaT' then null::datetime
            when original_table.data = 'N/A' then null::datetime
            when original_table.data = '' then null::datetime
            when position('/' in original_table.data) > 0 then null::datetime
            else original_table.data::datetime end as data_ref
        , original_table.source
        , original_table.py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_terminais')}} as original_table
    join cte_table
        on original_table.source = cte_table.source
        and original_table.py_timestamp = cte_table.py_timestamp
    where original_table.sn is not null
        and original_table.sn <> ''
)    
select *
    , {{table_id}} as id
from cte_final_table