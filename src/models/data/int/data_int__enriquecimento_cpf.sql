{{
    config(
        enabled=true,
        tags=["daily"]
    )
}}

select
    right('00000000000' || cpf_cnpj, 11) as cpf,
    nome_razao as nome_completo,
    (right(nasc_dt_abertura, 4) || '-' || substring(nasc_dt_abertura, 4, 2) || '-' || left(nasc_dt_abertura, 2))::date as dt_nascimento,
    sexo_porte as sexo,
    renda_faturamento as renda,
    estadocivil_matriz as estado_civil,
    coalesce(tipo_logr, '') || ' ' || coalesce(titulo_logr, '') || ' ' || coalesce(logradouro, '') as endereco,
    numero,
    complemento,
    bairro,
    cidade,
    uf,
    right('00000000' || cep::text, 8) as cep,
    coalesce(
        '+55' || ddd1::text || fone1::text,
        '+55' || ddd2::text || fone2::text,
        '+55' || ddd3::text || fone3::text,
        '+55' || ddd4::text || fone4::text,
        '+55' || ddd5::text || fone5::text,
        '+55' || ddd6::text || fone6::text,
        '+55' || ddd7::text || fone7::text,
        '+55' || ddd8::text || fone8::text
    ) as telefone,
    coalesce(
        email1,
        email2,
        email3
    ) as email
from {{ ref('data_csv_enriquecimento_20220929') }}
