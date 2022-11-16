{{
	config(
		materialized="table",
		tags=["daily"],
        enabled=false
	)
}}

with cte_table as (
    select origem
        , max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_cs_equipamento')}}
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
    group by origem
)
select original_table.codigo
    , original_table.origem
    , original_table.destino
    , original_table.tipo_movimento
    , case
        when original_table.quantidade = 'nan' then null
        when original_table.quantidade = 'None' then null
        when original_table.quantidade = 'NaT' then null
        when original_table.quantidade = 'N/A' then null
        when original_table.quantidade = '' then null
        else original_table.quantidade::float end as qtd
    , case 
        when original_table.preco_venda = 'nan' then null
        when original_table.preco_venda = 'None' then null
        when original_table.preco_venda = 'NaT' then null
        when original_table.preco_venda = 'N/A' then null
        when original_table.preco_venda = '' then null
        else original_table.preco_venda::float end as preco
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
from {{source('spectrum','lnd_xls_movimentacao_cs_equipamento')}} as original_table
join cte_table
    on original_table.origem = cte_table.origem
    and original_table.py_timestamp = cte_table.py_timestamp
where original_table.codigo is not null
    and original_table.quantidade is not null
    and original_table.codigo <> '' 
    
