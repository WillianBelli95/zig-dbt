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
    from {{source('spectrum','lnd_net_contratos')}}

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
    , case codcliente when '' then null else codcliente::bigint end as codcliente
    , cliente
    , documentocliente
    , representantelegal
    , emailrepresentantelegal
    , telefonerepresentantelegal
    , representantecomercial
    , emailrepresentantecomercial
    , telefonerepresentantecomercial
    , representantefinanceiro
    , emailrepresentantefinanceiro
    , telefonerepresentantefinanceiro
    , representanteoperacional
    , emailrepresentanteoperacional
    , telefonerepresentanteoperacional
    , case codcontrato when '' then null else codcontrato::bigint end as codcontrato
    , case codsituacaocontrato when '' then null else codsituacaocontrato::bigint end as codsituacaocontrato
    , situacaocontrato
    , case iniciocontrato when '' then null else iniciocontrato::date end as iniciocontrato
    , case terminocontrato when '' then null else terminocontrato::date end as terminocontrato
    , case codevento when '' then null else codevento::bigint end as codevento
    , evento
    , tipoevento
    , ufevento
    , municipioevento
    , paisevento
    , modelo
    , tipoadquirencia
    , tipooperacaoevento
    , eventofazreembolso
    , reembolsoevento
    , reembolsoonline
    , reembolsopaypal
    , reembolsoformulario
    , finder
    , case observacoes when '' then null else observacoes end as observacoes
    , case informacoesoperacionais when '' then null else informacoesoperacionais end as informacoesoperacionais
    , case informacoesfinanceiro when '' then null else informacoesfinanceiro end as informacoesfinanceiro
    , case banco when '' then null else banco end as banco
    , case codbanco when '' then null else codbanco::float::int end as codbanco
    , case tipoconta when '' then null else tipoconta end as tipoconta
    , case agencia when '' then null else agencia end as agencia
    , case conta when '' then null else conta end as conta
    , case digito when '' then null else digito end as digito
    , case documentoconta when '' then null else documentoconta end as documentoconta
    , case razaosocialconta when '' then null else razaosocialconta end as razaosocialconta
    , case chavepix when '' then null else chavepix end as chavepix
    , dms_timestamp
from cte_table
where rnk = 1
