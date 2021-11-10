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
    from {{source('spectrum','lnd_zig_promotion_infos')}}

    {% if is_incremental() %}
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        {% if get_start_run_hour() == 0 %}
            and partition_2::int in (date_part(day, getdate()), date_part(day, getdate() - interval '1 days') )
        {% else %}
            and partition_2::int = date_part(day, getdate())
        {% endif %}
    {% endif %}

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
    , dms_timestamp
{% if is_column_present('spectrum','lnd_zig_financial_adjusts', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
