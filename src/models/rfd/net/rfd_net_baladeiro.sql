{{
    config(
        enabled=true,
        materialized='incremental',
        unique_id='id',
        tags=['daily']
    )
}}

with cte_table as (
    select
        *,
        rank() over(order by py_timestamp desc) as rnk
    from {{ source('spectrum', 'lnd_py_baladeiro') }}
    where 1=1
        {% if is_incremental() %}
        and partition_0::int = date_part(year, current_date)
        and partition_1::int = date_part(month, current_date)
        and partition_2::int = date_part(day, current_date)
        {% endif %}
)
select
    baladeiro_id::int as baladeiro_id,
    vchdocumento,
    vchnome,
    vchemail,
    vchsenha,
    vchtelefone,
    vchlogradouro,
    vchnumero,
    vchcomplemento,
    vchcep,
    vchbairro,
    vchcidade,
    chrsiglauf,
    vchqrcode,
    vchimagem,
    dtmcadastro,
    case bitconfirmado when 'True' then true else false end as bitconfirmado,
    guidconfirmacao,
    guidrecuperasenha,
    case bitativo when 'True' then true else false end as bitativo,
    {{ normalize_null_values('numsaldo', 'float') }} as numsaldo,
    {{ normalize_null_values('dtmRecuperaSenha', 'datetime') }} as dtmRecuperaSenha,
    numValorBonus,
    vchBillingAgreement,
    vchSenhaEletronica,
    chrSexo,
    {{ normalize_null_values('sdtNascimento', 'datetime') }} as sdtNascimento,
    {{ normalize_null_values('dtmConfirmacao', 'datetime') }} as dtmConfirmacao,
    vchTipoDocumento,
    vchCodigoParceiro,
    vchPayPalEmail,
    vchSobrenome,
    Pais_ID,
    vchTokenCriptografia,
    {{ normalize_null_values('dtmTrocaDeEmail', 'datetime') }} as dtmTrocaDeEmail,
    intCodigoClienteCriacao,
    tnyStatus,
    vchPublicImageId,
    vchHash,
    bitAceitePoliticaPrivacidade,
    vchIdBraintree,
    tnyAplicativo,
    vchTokenGoogle,
    vchTokenFacebook,
    vchSexoOutro,
    py_timestamp
from cte_table
where rnk = 1