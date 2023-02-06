{{
	config(
		materialized="incremental",
		unique_key=["pessoa_id", "transacao_id", "vchtipo"],
        post_hook="delete from {{this}} where op = 'D'",
        tags=["netpdv", "hourly"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_net_pessoaoptin_dd66bd6dcc5b6bdae24d0d6d8997317d' -%}

with cte_table as (
    select
        *,
        row_number() over(
            partition by "pessoa_id", "transacao_id", "vchtipo"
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
