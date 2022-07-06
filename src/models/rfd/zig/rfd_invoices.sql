{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_invoices' -%}

with cte_table as (
    select *
        , lead(pdfurl, 1) over(partition by id order by dms_timestamp asc) pdfurl_lead
        , row_number() over(
            partition by id
            order by
                case when "xml" is null then 1 else 0 end asc
                , dms_timestamp desc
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
        {% else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {% endif %}
    {% endif %}
)
select id
    , mode
    , createdat
    , "date"
    , createdby
    , case isissued when 'true' then true else false end as isissued
    , eventid
    , placeid
    , fiscalprofile
    , issuerrequest
    , "xml"
    , coalesce(pdfurl, pdfurl_lead) as pdfurl
    , qrcodeurl
    , imgurl
    , cpf
    , cnpj
    , request
    , case ismanual when 'true' then true else false end as ismanual
    , case isissuing when 'true' then true else false end asisissuing
    , error
    , everestuploadtime
    , issuedafter
    , case iscanceled when 'true' then true else false end as iscanceled
    , shouldretrygetxml
    , canceledxml
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
