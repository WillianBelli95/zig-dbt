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
    from {{source('spectrum','lnd_net_servicos_contratados')}}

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
select dms_id
    , case codcontrato when '' then null else codcontrato::bigint end as codcontrato
    , case codevento when '' then null else codevento::bigint end as codevento
    , case codservico when '' then null else codservico::bigint end as codservico
    , servico
    , condicaopagamento
    , formapagamento
    , cobranca
    , case prazolimiteantecipado
        when 'NaT' then null
        when '' then null
        else prazolimiteantecipado::date end as prazolimiteantecipado
    , case qtddiaspostecipado when '' then null else qtddiaspostecipado::float::bigint end as qtddiaspostecipado
    , dms_timestamp
from cte_table
where rnk = 1