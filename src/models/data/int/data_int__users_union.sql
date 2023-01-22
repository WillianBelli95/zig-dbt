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
    where dms_timestamp::datetime > (select max(dbt_timestamp) from {{ this }} where sistema = 'zig') 
{%- endif %}

union all

select md5(pessoa_id::text || 'net') as sk_users
	, pessoa_id::text as cd_users
	, initcap(trim(vchnome)) as nome_completo
	, split_part(initcap(trim(vchnome)), ' ', 1) as primeiro_nome
	, right('00000000000' || vchdocumento, 11) as documento
    , sdtnascimento::date as aniversario
    , case
        when upper(chrsexo) = 'M' then 'Masculino'
        when upper(chrsexo) = 'F' then 'Feminino'
        when chrsexo is null then 'Sem Info'
        else 'Outro'
    end as genero
    , coalesce(vchemail1, vchemail2) as email
    , coalesce('+55' || sntdddfone1 || vchfone1, '+55' || sntdddfone2 || vchfone2) as celular
	, false as estrangeiro
    , 'net' as sistema
	, dms_timestamp::datetime as dbt_timestamp
from {{ ref('rfd_pessoa') }}
{%- if is_incremental() %}
    where dms_timestamp > (select max(dbt_timestamp) from {{ this }} where sistema = 'net') 
{%- endif %}

union all

select md5(baladeiro_id::text || 'bal') as sk_users
	, baladeiro_id::text as cd_users
	, initcap(trim(vchnome)) as nome_completo
	, split_part(initcap(trim(vchnome)), ' ', 1) as primeiro_nome
	, right('00000000000' || vchdocumento, 11) as documento
    , sdtNascimento::date as aniversario
    , case
        when upper(chrsexo) = 'M' then 'Masculino'
        when upper(chrsexo) = 'F' then 'Feminino'
        when chrsexo is null then 'Sem Info'
        else 'Outro'
    end as genero
    , vchemail as email
    , case when length(vchtelefone) >= 11 then '+55' || right(vchtelefone, 11) else null end as celular
	, false as estrangeiro
    , 'bal' as sistema
	, dms_timestamp::datetime as dbt_timestamp
from {{ ref('rfd_net_baladeiro') }}
where 1=1
    and vchtipodocumento = 'CPF'
{%- if is_incremental() %}
    and dms_timestamp > (select max(dbt_timestamp) from {{ this }} where sistema = 'bal') 
{%- endif %}
