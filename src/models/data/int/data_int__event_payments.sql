{{
    config(
        materialized="incremental",
        unique_key="dbt_id"
    )
}}

{% if is_incremental() %}
with cte_filter as (
    select userid
        , eventid
    from {{ ref('data_int__transaction_payments') }}
    where dms_timestamp > (select max(dms_timestamp) from {{ this }})
    group by 1, 2
)
{% endif %}
select
    md5(userid || eventid || paymenttype || transactiontype || case isrelativetotip when true then 'true' else 'false' end) as dbt_id
    , userid
    , placeid
    , eventid
    , paymenttype
    , transactiontype
    , isrelativetotip
    , max(dms_timestamp) as dms_timestamp
    , sum(paid) as paid
    , sum(not_paid) as not_paid
from
    {{ ref('data_int__transaction_payments') }} as data_int__transaction_payments
{% if is_incremental() %}
join
    cte_filter
on
    data_int__transaction_payments.userid = cte_filter.userid
    and data_int__transaction_payments.eventid = cte_filter.eventid
{% endif %}
group by 1, 2, 3, 4, 5, 6, 7