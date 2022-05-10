{{
	config(
        enabled=true,
		materialized="incremental",
		unique_key="id"
	)
}}

{% set table_id = "md5(codigoevento || codsessao || pessoa_id)" %}

with cte_table as (
    select {{ table_id }} as id
        , codigoevento::float::int as codigoevento
        , case codsessao
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else codsessao::float::int end as "codigosessao"
        , case pessoa_id
            when 'None' then null
            when 'nan' then null
            when 'NaT' then null
            else pessoa_id::float::int end as pessoa_id
        , row_number() over(partition by {{ table_id }} order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_pessoa_sessao')}}
    where 1=1
    {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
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
    and pessoa_id is not null
