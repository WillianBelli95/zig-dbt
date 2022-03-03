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
    from {{source('spectrum','lnd_net_configuracoes_servicos_contratados')}}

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
    , case codevento
        when '' then null::float::int
        when 'nan' then null::float::int
        when 'NaT' then null::float::int
        when 'None' then null::float::int
        else codevento::float::int end as codevento
    , case codcontrato
        when '' then null::float::int
        when 'nan' then null::float::int
        when 'NaT' then null::float::int
        when 'None' then null::float::int
        else codcontrato::float::int end as codcontrato
    , case codservico
        when '' then null::float::int
        when 'nan' then null::float::int
        when 'NaT' then null::float::int
        when 'None' then null::float::int
        else codservico::float::int end as codservico
    , servico
    , tipocobrancaservico
    , case valorreferencia
        when '' then null::float
        when 'nan' then null::float
        when 'NaT' then null::float
        when 'None' then null::float
        else valorreferencia::float end as valorreferencia
    , case valorinicial
        when '' then null::float
        when 'nan' then null::float
        when 'NaT' then null::float
        when 'None' then null::float
        else valorinicial::float end as valorinicial
    , case valorfinal
        when '' then null::float
        when 'nan' then null::float
        when 'NaT' then null::float
        when 'None' then null::float
        else valorfinal::float end as valorfinal
    , dms_timestamp
from cte_table
where rnk = 1
