{{
	config(
		materialized="incremental",
		unique_key="id",
        post_hook="delete from {{this}} where op = 'D'",
        tags=["hourly", "zigpay"]
	)
}}

{%- set source_schema = 'spectrum' -%}
{%- set source_table = 'lnd_zig_promotion_infos' -%}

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
    {{ incremental_partition_where() }}
)
select id
    , case isdeleted when 'true' then true else false end as isdeleted
    , createdat
    , discountpercentagediscount
    , expiresin
    , maxuses
    , "name"
    , "description"
    , placeids
    , discountproductsids
    , offlineid
    , weekdays
    , begintime
    , endtime
    , frequencyofearning
    , typeofdiscount
    , bonusvalue
    , guestlist
    , checkintime
    , birthdayperson
    , gender
    , minimumvalueconsumed
    , maximumvalueconsumed
    , productsconsumed
    , productsconsumedquantity
    , minimumplacefrequency
    , maximumplacefrequency
    , case ppuusage when 'true' then true else false end as ppuusage
    , minimumrechargevalue
    , case isactive when 'true' then true else false end as isactive
    , discountcashdiscount
    , case everybody when 'true' then true else false end as everybody
    , case eventonly when 'true' then true else false end as eventonly
    , case automaticmessages when 'true' then true else false end as automaticmessages
    , discountlimit
    , case whatsup when 'true' then true else false end as whatsup
    , dms_timestamp
{% if is_column_present(source_schema, source_table, 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
