{{
	config(
		materialized="incremental",
		unique_key=["sntCodigoEmpresa", "intCodigoCliente", "vchCodigoPonto", "Concessionaria_ID"],
        post_hook="delete from {{this}} where op = 'D'",
        tags=["netpdv", "hourly"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_net_pontovendaconcessionaria' -%}

with cte_table as (
    select
        *,
        row_number() over(
            partition by "sntCodigoEmpresa", "intCodigoCliente", "vchCodigoPonto", "Concessionaria_ID"
            order by
                dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {{ incremental_partition_where() }}
)
select
    {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    {%- else %}
	'I' as op,
    {%- endif %}
    *
from
    cte_table
where
    rnk = 1
