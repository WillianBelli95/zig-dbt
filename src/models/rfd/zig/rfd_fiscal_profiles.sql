{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_fiscal_profiles' -%}

with cte_table as (
    select *
        , row_number() over(
            partition by id
            order by
                dms_timestamp desc
            {%- if is_column_present(source_schema, source_table, 'op') > 0 %}
                , case op
                    when 'D' then 1
                    when 'U' then 2
                    when 'I' then 3
                    else 4
                end asc
            {%- else %}
            {%- endif %}
        ) as rnk
    from {{source(source_schema, source_table)}}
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

select id
    , createdat
    , updatedat
    , isdeleted
    , organizationid
    , "name"
    , replace(REGEXP_REPLACE(split_part(org, ',', 1), '[A-z."(/-]+', ''), ' ','') as org_cnpj
    , replace(split_part(org, ',', 2),'\"', '') as org_razao_social
    , replace(split_part(org, ',', 3),'\"', '') as org_nome_fantasia
    , replace(split_part(org, ',', 4),'\"', '') as org_regime_tributario
    , replace(split_part(org, ',', 5),'\"', '') as org_inscricao_estadual
    , replace(split_part(org, ',', 6),'\"', '') as org_inscricao_municipal
    , replace(replace(split_part(org, ',', 7),'\"', ''), ')', '') as org_codigo_municipio
    , replace(replace(split_part(contact, ',', 1), '(', ''), '\"', '') as contact_email
    , replace(replace(split_part(contact, ',', 2), ')', ''), '\"', '') as contact_telefone
    , replace(replace(split_part("address", ',', 1), '(', ''), '\"', '') as address_logradouro
    , replace(split_part("address", ',', 2), '\"', '') as address_numero
    , replace(split_part("address", ',', 3), '\"', '') as address_complemento
    , replace(split_part("address", ',', 4), '\"', '') as address_bairro
    , replace(split_part("address", ',', 5), '\"', '') as address_cep
    , replace(split_part("address", ',', 6), '\"', '') as address_municipio
    , replace(replace(split_part("address", ',', 7), ')', ''), '\"', '') as address_uf
    , replace(replace(split_part(nfce, ',', 1), '(', ''), '\"', '') as nfce_csc_nfce_producao
    , replace(split_part(nfce, ',', 2), '\"', '') as nfce_id_nfce_producao
    , replace(split_part(nfce, ',', 3), '\"', '') as nfce_certificado
    , replace(split_part(nfce, ',', 4), '\"', '') as nfce_senha_certificado
    , replace(split_part(nfce, ',', 5), '\"', '') as nfce_cert_info
    , replace(split_part(nfce, ',', 6), '\"', '') as nfce_id_nfce_homologacao
    , replace(replace(split_part(nfce, ',', 7), ')', ''), '\"', '') as nfce_csc_nfce_homologacao
    , replace(replace(sat, '(', ''), ')', '') as sat_numero_serie_sat
    , focustoken
    , focustokenstaging
    , focusid
    , ibxprintername
    , fiscalmode
    , satkey
	, dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
