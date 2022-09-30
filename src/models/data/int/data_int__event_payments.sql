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
    md5(
        data_int__transaction_payments.userid ||
        data_int__transaction_payments.eventid ||
        data_int__transaction_payments.paymenttype ||
        data_int__transaction_payments.transactiontype || 
        case data_int__transaction_payments.isrelativetotip when true then 'true' else 'false' end
    ) as dbt_id
    , data_int__transaction_payments.userid
    , data_int__transaction_payments.placeid
    , data_int__transaction_payments.eventid
    , data_int__transaction_payments.paymenttype
    , data_int__transaction_payments.transactiontype
    , data_int__transaction_payments.isrelativetotip
    , max(data_int__transaction_payments.dms_timestamp) as dms_timestamp
    , sum(data_int__transaction_payments.paid) as paid
    , sum(data_int__transaction_payments.not_paid) as not_paid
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