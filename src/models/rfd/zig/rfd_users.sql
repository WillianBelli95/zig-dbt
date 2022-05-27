{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_users' -%}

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
    , createdby
    , createdat
    , updatedat
    , case isdeleted when 'true' then true else false end as isdeleted
    , case isforeign when 'true' then true else false end as isforeign
    , cpf
    , email
    , resetpasstoken
    --, cpfdata
    , phone
    , birthdate
    , gender
    , case isblocked when 'true' then true else false end as isblocked
    , case isblockedfromapp when 'true' then true else false end as isblockedfromapp
    , case hassetupcomplete when 'true' then true else false end as hassetupcomplete
    , setupcompletedat
    --, auth
    , "name"
    --, "password"
    , avatar
    , case hasreceivedfirstcardbonus when 'true' then true else false end as hasreceivedfirstcardbonus
    , ppulimit
    , case iswaitingforcpfdata when 'true' then true else false end as iswaitingforcpfdata
    --, "state"
    , greeting
    , blockedreason
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
