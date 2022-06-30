{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'"
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_cards' -%}

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from {{source(source_schema, source_table)}}
    where 1=1
    {%- if is_incremental() %}
        {%- if get_start_run_hour() == 0 %}
        and ((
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
        ))
        {%- else %}
            and partition_0::int = date_part(year, current_date)
            and partition_1::int = date_part(month, current_date)
            and partition_2::int = date_part(day, current_date)
        {%- endif %}
    {%- endif %}
)
select id
    , createdat
    , createdby
    , case isdeleted when 'true' then true else false end as isdeleted
    , split_part(split_part(acquirers, ',', 1), '(', 2) as acquirers_acquirer
    , split_part(split_part(acquirers, ',', 2), ')', 1) as acquirers_id
    , cvv
    , brand
    , lastdigits
    , userid
    , verificationamount
    , verificationrefunded
    , case verified when 'true' then true else false end as verified
    , verificationchargedat
    , verificationacquirertransaction
    , nullif(replace(split_part(address, ',', 1), '(', ''), '') as address_country
    , nullif(split_part(address, ',', 2), '') as address_state
    , nullif(split_part(address, ',', 3), '') as address_city
    , nullif(split_part(address, ',', 4), '') as address_neighborhood
    , nullif(split_part(address, ',', 5), '') as address_street
    , nullif(split_part(address, ',', 6), '') as address_streetnumber
    , nullif(replace(split_part(address, ',', 7), ')', ''), '') as address_zipcode
    , firstdigits
    , cardhash
    , holdername
    , expirationmonth
    , expirationyear
    , dms_timestamp
{%- if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{%- else %}
	, 'I' as op
{%- endif %}
from cte_table
where rnk = 1
