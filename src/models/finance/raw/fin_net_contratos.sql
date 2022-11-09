{{
	config(
		materialized="incremental",
        unique_key="dms_id",
		tags=["hourly"],
        enabled=true
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by "dms_id" order by "dms_timestamp" desc) as rnk
    from {{source('spectrum','lnd_net_contratos')}}
    where 1=1
    {% if is_incremental() -%}
        {% if get_start_run_hour() == 0 -%}
        and (
            partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        ) or (
            partition_0::int = date_part(year, current_date - interval '1 days')
            and partition_1::int = date_part(month, current_date - interval '1 days')
            and partition_2::int = date_part(day, current_date - interval '1 days')
        ) or (
            partition_0::int = date_part(year, current_date + interval '1 days')
            and partition_1::int = date_part(month, current_date + interval '1 days')
            and partition_2::int = date_part(day, current_date + interval '1 days')
        )
        {% else -%}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif -%}
    {% endif -%}
)
select dms_id
    , {{ normalize_null_values('codcliente', 'int') }} as codcliente
    , cliente
    , documentocliente
    , representantelegal
    , emailrepresentantelegal
    , telefonerepresentantelegal
    , {{ normalize_null_values('representantecomercial', '') }} as representantecomercial
    , {{ normalize_null_values('emailrepresentantecomercial', '') }} as emailrepresentantecomercial
    , {{ normalize_null_values('telefonerepresentantecomercial', '') }} as telefonerepresentantecomercial
    , {{ normalize_null_values('representantefinanceiro', '') }} as representantefinanceiro
    , {{ normalize_null_values('emailrepresentantefinanceiro', '') }} as emailrepresentantefinanceiro
    , {{ normalize_null_values('telefonerepresentantefinanceiro', '') }} as telefonerepresentantefinanceiro
    , {{ normalize_null_values('representanteoperacional', '') }} as representanteoperacional
    , {{ normalize_null_values('emailrepresentanteoperacional', '') }} as emailrepresentanteoperacional
    , {{ normalize_null_values('telefonerepresentanteoperacional', '') }} as telefonerepresentanteoperacional
    , {{ normalize_null_values('codcontrato', 'bigint') }} as codcontrato
    , {{ normalize_null_values('codsituacaocontrato', 'bigint')}} as codsituacaocontrato
    , situacaocontrato
    , {{ normalize_null_values('iniciocontrato', 'date') }} as iniciocontrato
    , {{ normalize_null_values('terminocontrato', 'date') }} as terminocontrato
    , {{ normalize_null_values('codevento', 'bigint') }} as codevento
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
    , {{ normalize_null_values('observacoes', '') }} as observacoes
    , {{ normalize_null_values('informacoesoperacionais', '') }} as informacoesoperacionais
    , {{ normalize_null_values('informacoesfinanceiro', '') }} as informacoesfinanceiro
    , {{ normalize_null_values('banco', '') }} as banco
    , {{ normalize_null_values('codbanco', 'int') }} as codbanco
    , {{ normalize_null_values('tipoconta', '') }} as tipoconta
    , {{ normalize_null_values('agencia', '') }} as agencia
    , {{ normalize_null_values('conta', '') }} as conta
    , {{ normalize_null_values('digito', '') }} as digito
    , trim(replace(replace(replace({{ normalize_null_values('documentoconta', '') }}, '.', ''), '-', ''), '/', '')) as documentoconta
    , {{ normalize_null_values('razaosocialconta', '') }} as razaosocialconta
    , {{ normalize_null_values('chavepix', '') }} as chavepix
    , repasseautomatico
    , modulocontrato
    , PeriodicidadeFaturamento
    , produto
    , {{ normalize_null_values('DataCriacaoProposta', 'datetime') }} as DataCriacaoProposta
    , {{ normalize_null_values('DataUltimaAlteracaoProposta', 'datetime') }} as DataUltimaAlteracaoProposta
    , {{ normalize_null_values('DataContratoAssinadoBackoffice', 'datetime') }} as DataContratoAssinadoBackoffice
    , {{ normalize_null_values('Polo', '') }} as polo
    , dms_timestamp
from cte_table
where rnk = 1
