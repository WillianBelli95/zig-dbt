{{
	config(
		materialized="incremental",
        unique_key="dms_id",
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_valores_ref_cobranca_sessao')}}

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
select codevento::bigint as codevento
    , case codsessao
        when 'nan' then null
        when '' then null
        else codsessao::float::bigint end as codsessao
    , datareferencia::datetime as datareferencia
    , situacaofechamento
    , datafechamento::datetime as datafechamento
    , qtdcartoesutilizados::float::bigint as qtdcartoesutilizados
    , qtdpessoas::float::bigint as qtdpessoas
    , qtdterminais::float::bigint as qtdterminais
    , qtdnotasfiscais::float::bigint as qtdnotasfiscais
    , dms_id
    , dms_timestamp
from cte_table
where rnk = 1
