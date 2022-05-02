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
    , {{ normalize_null_values('codcliente', 'int') }}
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
    , {{ normalize_null_values('codcontrato', 'bigint') }}
    , {{ normalize_null_values('codsituacaocontrato', 'bigint')}}
    , situacaocontrato
    , {{ normalize_null_values('iniciocontrato', 'date') }}
    , {{ normalize_null_values('terminocontrato', 'date') }}
    , {{ normalize_null_values('codevento', 'bigint') }}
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
    , {{ normalize_null_values('observacoes', '') }}
    , {{ normalize_null_values('informacoesoperacionais', '') }}
    , {{ normalize_null_values('informacoesfinanceiro', '') }}
    , {{ normalize_null_values('banco', '') }}
    , {{ normalize_null_values('codbanco', '') }}
    , {{ normalize_null_values('tipoconta', '') }}
    , {{ normalize_null_values('agencia', '') }}
    , {{ normalize_null_values('conta', '') }}
    , {{ normalize_null_values('digito', '') }}
    , {{ normalize_null_values('documentoconta', '') }}
    , {{ normalize_null_values('razaosocialconta', '') }}
    , {{ normalize_null_values('chavepix', '') }}
    , repasseautomatico
    , modulocontrato
    , dms_timestamp
from cte_table
where rnk = 1
