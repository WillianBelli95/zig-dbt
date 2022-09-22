{{
    config(
        materialized="incremental",
        unique_key="dbt_id",
        enabled=false
    )
}}

with cte_table as (
    select transactionid
    from {{ ref('rfd_buyer_payments') }}
    where 1=1
    {% if is_incremental() %}
        and dms_timestamp > (select max(dms_timestamp) from {{ this }})
    {% endif %}
    group by 1
)

select md5(rfd_buyer_payments.userid || rfd_buyer_payments.transactionid) as dbt_id
    , rfd_buyer_payments.userid
	, rfd_buyer_payments.placeid
	, rfd_buyer_payments.eventid
	, rfd_buyer_payments.transactionid
	, rfd_buyer_payments.paymenttype
	, rfd_buyer_payments.transactiontype
	, rfd_buyer_payments.isrelativetotip
	, sum(case rfd_buyer_payments.paid when true then rfd_buyer_payments.value else 0 end)::float / 100 as paid
	, sum(case rfd_buyer_payments.paid when false then rfd_buyer_payments.value else 0 end)::float / 100 as not_paid
    , max(rfd_buyer_payments.dms_timestamp) as dms_timestamp
from {{ ref('rfd_buyer_payments') }} as rfd_buyer_payments
join cte_table on rfd_buyer_payments.transactionid = cte_table.transactionid
where 1=1
    and not isrefunded
group by 1, 2, 3, 4, 5, 6, 7, 8
