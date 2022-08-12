{{
	config(
		materialized="incremental",
		unique_key="sk_users"
	)
}}

select md5(id || 'zig') as sk_users
	, id as cd_users
	, initcap(trim(case isforeign when true then null else "name" end)) as nome_completo
	, split_part(initcap(trim(case isforeign when true then null else "name" end)), ' ', 1) as primeiro_nome
	, case
        when len(cpf) > 14 then 'Sem Info'
        else cpf
    end as documento
    , birthdate::date as aniversario
    , case
        when gender = 'Male' then 'Masculino'
        when gender = 'Female' then 'Feminino'
        when gender = 'Other' then 'Outro'
        when gender is null then 'Sem Info'
        else 'Validar'
    end as genero
    , email
    , phone as celular
    , case isforeign when 'true' then true else false end as estrangeiro
    , 'zig' as sistema
    , dms_timestamp::datetime as dbt_timestamp
from {{ ref('rfd_users') }}
{%- if is_incremental() %}
    where dms_timestamp::datetime > (select max(dbt_timestamp) from {{ this }}) 
{%- endif %}

union all

select md5(pessoa_id::text || 'net') as sk_users
	, pessoa_id::text as cd_users
	, initcap(trim(vchnome)) as nome_completo
	, split_part(initcap(trim(vchnome)), ' ', 1) as primeiro_nome
	, right('00000000000' || vchdocumento, 11) as documento
    , sdtnascimento::date as aniversario
    , case
        when chrsexo = 'M' then 'Masculino'
        when chrsexo = 'F' then 'Feminino'
        when chrsexo = 'I' then 'Outro'
        when chrsexo = '1' then 'Outro'
        when chrsexo = '2' then 'Outro'
        when chrsexo = '4' then 'Outro'
        when chrsexo = '6' then 'Outro'
        when chrsexo = '' then 'Outro'
        when chrsexo is null then 'Sem Info'
        else 'Validar'
    end as genero
    , coalesce(vchemail1, vchemail2) as email
    , coalesce('+55' || sntdddfone1 || vchfone1, '+55' || sntdddfone2 || vchfone2) as celular
	, false as estrangeiro
    , 'net' as sistema
	, py_timestamp as dbt_timestamp
from {{ ref('rfd_pessoa') }}
{%- if is_incremental() %}
    where py_timestamp > (select max(dbt_timestamp) from {{ this }}) 
{%- endif %}
