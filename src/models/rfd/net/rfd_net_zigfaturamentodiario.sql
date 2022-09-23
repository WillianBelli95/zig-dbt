{{
	config(
		materialized="table",
        tags=['daily']
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_py_zigfaturamentodiario' %}

with cte_table as (
    select
        id::int as id
        , case bittotem when 'True' then true else false end as bittotem
        , numvalor::float::int as numvalor
        , numtaxaqr::float::int as numtaxaqr
        , vchorigem
        , numtaxaapp::float::int as numtaxaapp
        , proposta_id::int as proposta_id
        , dtmreferencia::datetime::date as dtmreferencia
        , vchadquirente
        , numtaxasistema::float::int as numtaxasistema
        , intcodigocliente::int as intcodigocliente
        , historicoenvio_id::int as historicoenvio_id
        , dtmvencimentotaxa::datetime as dtmvencimentotaxa
        , tnycategoriadados::float::int as tnycategoriadados
        , tnyformapagamento::float::int as tnyformapagamento
        , vchformapagamento
        , numtaxaantecipacao::float::int as numtaxaantecipacao
        , tnytipoadquirencia::float::int as tnytipoadquirencia
        , vchtipoadquirencia
        , vchtipoequipamento
        , case considerafaturamento when 'True' then true else false end as considerafaturamento
        , numtaxaformapagamento::float::int as numtaxaformapagamento
        , tnytipoformapagamento::float::int as tnytipoformapagamento
        , zigfaturamentodiario_id::int as zigfaturamentodiario_id
        , py_timestamp
        , rank() over(partition by "py_timestamp") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
