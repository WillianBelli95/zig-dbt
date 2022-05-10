{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source('spectrum','lnd_zig_invoices')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, current_date)
		and partition_1::int = date_part(month, current_date)
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, current_date), date_part(day, current_date - interval '1 days') )
        {% else %}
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
    , pdfurl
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
{% if is_column_present('{{ this.schema }}','{{ this.table }}', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
