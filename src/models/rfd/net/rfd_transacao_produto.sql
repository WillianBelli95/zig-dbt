{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="id"
	)
}}

{% set table_id = "md5(transacao_id::text || coalesce(id_produto,'')::text)"  %}

with cte_table as (
    select distinct {{ table_id }} as id
        , transacao_id::int transacao_id
        , id_produto
        , codigoevento::float::int as codigoevento
        , case codsessao
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else codsessao::float::int end as "codigosessao"
        , categoria_produto
        , produto
        , qtd::int as qtd
        , valor_unitario::float as valor_unitario
        , valor_total::float as valor_total
        , py_timestamp
        , row_number() over(partition by {{ table_id }} order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_transacao_produto')}}
    where 1=1
    {% if is_incremental() %}
        and py_timestamp > ( select max(py_timestamp) from {{this}} )
        {% if get_start_run_hour() == 0 %}
        and ((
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
        ))
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select *
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
