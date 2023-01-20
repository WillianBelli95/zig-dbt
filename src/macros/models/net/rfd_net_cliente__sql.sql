{%- macro rfd_net_cliente__sql() -%}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_net_cliente' -%}
{%- set partition_key = 'intCodigoCliente' -%}
{%- set partition_order = 'dms_timestamp' -%}
{%- set partition_alias = '' -%}

with cte_table as (
    select
        *,
        row_number() over(
            partition by
                {{ partition_key }}
            order by
                {{ partition_order }} desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op when 'D' then 1 when 'U' then 2 when 'I' then 3 else 4 end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{ source(source_schema, source_table) }}
    where 1=1
    {{
        lambda_filter(
            column_name=partition_order,
            column_table_alias=partition_alias
        )
    }}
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

{%- endmacro -%}