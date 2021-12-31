{{
	config(
        enabled=false,
		materialized="incremental",
		unique_key="documento"
	)
}}

with cte_table as (
    select distinct documento
        , nome
        , sexo
        , nascimento
        , email
        , telefone
        , estado
        , cidade
        , logradouro
        , numero
        , complemento
        , bairro
        , row_number() over(partition by documento order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_pessoa')}}
    
    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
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
