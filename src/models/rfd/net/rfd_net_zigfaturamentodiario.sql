{{
	config(
		materialized="table"
	)
}}

{% set source_schema = 'spectrum' %}
{% set source_table = 'lnd_net_abt_zigfaturamentodiario' %}

with cte_table as (
    select
        id
        , bittotem
        , numvalor
        , numtaxaqr
        , vchorigem
        , numtaxaapp
        , proposta_id
        , dtmreferencia::datetime as dtmreferencia
        , vchadquirente
        , numtaxasistema
        , intcodigocliente
        , historicoenvio_id
        , dtmvencimentotaxa::datetime as dtmvencimentotaxa
        , tnycategoriadados
        , tnyformapagamento
        , vchformapagamento
        , numtaxaantecipacao
        , tnytipoadquirencia
        , vchtipoadquirencia
        , vchtipoequipamento
        , considerafaturamento
        , numtaxaformapagamento
        , tnytipoformapagamento
        , zigfaturamentodiario_id
        , _airbyte_ab_id
        , _airbyte_emitted_at
        , rank() over(partition by "_airbyte_emitted_at") as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
)
select *
from cte_table
where rnk = 1
