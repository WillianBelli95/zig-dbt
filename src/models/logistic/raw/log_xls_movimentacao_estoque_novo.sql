{{
	config(
		materialized="table",
        enabled=false
	)
}}

with cte_table as (
    select origem
        , max(py_timestamp) as py_timestamp
    from {{source('spectrum','lnd_xls_movimentacao_estoque_novo')}}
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
select case
        when original_table.serial = '' then original_table.tipo_equipamento
        else original_table.serial end as codigo
    , original_table.tipo_equipamento
    , original_table.status_do_equipamento
    , original_table.local_origem
    , original_table.local_destino
    , original_table.tipo_local_destino
    , original_table.polo_destino
    , original_table.tipo_movimentacao
    , case original_table.quantidade
        when 'nan' then null
        when 'None' then null
        when 'NaT' then null
        when 'N/A' then null
        when '' then null
        else original_table.quantidade::float::bigint end as qtd
    , case original_table.preco_venda
        when 'nan' then null::float
        when 'None' then null::float
        when 'NaT' then null::float
        when 'N/A' then null::float
        when '' then null::float
        else original_table.preco_venda::float end as preco
    , case
        when original_table.data_da_ultima_movimentacao = 'nan' then null::datetime
        when original_table.data_da_ultima_movimentacao = 'None' then null::datetime
        when original_table.data_da_ultima_movimentacao = 'NaT' then null::datetime
        when original_table.data_da_ultima_movimentacao = 'N/A' then null::datetime
        when original_table.data_da_ultima_movimentacao = '' then null::datetime
        when position('/' in original_table.data_da_ultima_movimentacao) > 0 then null::datetime
        else original_table.data_da_ultima_movimentacao::datetime end as data_da_ultima_movimentacao
    , case
        when original_table.data_prevista_de_retorno = 'nan' then null::datetime
        when original_table.data_prevista_de_retorno = 'None' then null::datetime
        when original_table.data_prevista_de_retorno = 'NaT' then null::datetime
        when original_table.data_prevista_de_retorno = 'N/A' then null::datetime
        when original_table.data_prevista_de_retorno = '' then null::datetime
        when position('/' in original_table.data_prevista_de_retorno) > 0 then null::datetime
        else original_table.data_prevista_de_retorno::datetime end as data_prevista_de_retorno
    , original_table.origem as source
    , original_table.py_timestamp
from {{source('spectrum','lnd_xls_movimentacao_estoque_novo')}} as original_table
join cte_table
    on original_table.origem = cte_table.origem
    and original_table.py_timestamp = cte_table.py_timestamp
where quantidade is not null
    and codigo <> ''
    and codigo is not null
