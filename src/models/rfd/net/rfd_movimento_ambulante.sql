{{
	config(
		materialized="incremental",
		unique_key="movimentoambulante_id"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by movimentoambulante_id order by py_timestamp desc) as rnk
    from {{source('spectrum','lnd_net_movimento_ambulante')}}
    where 1=1
    {% if is_incremental() %}
        {% if get_start_run_hour() == 0 %}
        and (
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            and partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            and partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select movimentoambulante_id::int as movimentoambulante_id
    , intcodigocliente::int as intcodigocliente
    , vchcodigoponto
    , vchloginoperador
    , vchserialterminal
    , intcodigocontrole::int as intcodigocontrole
    , case sdtdata
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else sdtdata::datetime end as sdtdata
    , case sdtdatahora
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else sdtdatahora::datetime end as sdtdatahora
    , tnystatus::int as tnystatus
    , numvalor::float as numvalor
    , tnytipomovimentoambulante::int as tnytipomovimentoambulante
    , vchrg
    , case idbag
        when '' then null
        else idbag::float::int end as idbag
    , case sdtdatahoraconfirmacao
        when '' then null
        when 'nan' then null
        when 'NaT' then null
        when 'None' then null
        else sdtdatahoraconfirmacao::datetime end as sdtdatahoraconfirmacao
    , dtmcadastro::datetime as dtmcadastro
    , case bitconsignado
        when 'True' then true
        else false end as bitconsignado
    , vchdescricaotipomovimento
    , tnyordemexibicao::int as tnyordemexibicao
    , py_timestamp
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
