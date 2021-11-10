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
    from {{source('spectrum','lnd_zig_recharges')}}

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
SELECT id
    , offlineid
    , createdat
    , createdby
    , case isdeleted when 'true' then True else False end as isdeleted
    , bonustype
    , "date"
    , case isexpired when 'true' then True else False end as isexpired
    , expiresat
    , paymentmethod
    , reason
    , rechargescope
    , refundobs
    , placeid
    , eventid
    , case isrefunded when 'true' then True else False end as isrefunded
    , refundedat
    , refundedby
    , relativeto
    , totalvalue
    , transactionid
    , "type"
    , usedvalue
    , authorid
    , userid
    , validplaces
    , innovaroid
    , dms_timestamp
{% if is_column_present('spectrum','lnd_zig_financial_adjusts', 'op') > 0 %}
    , coalesce(op, 'I') as op
{% else %}
	, 'I' as op
{% endif %}
from cte_table
where rnk = 1
