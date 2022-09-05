{{
    config(
        enabled=true,
        materialized="incremental",
        unique_key = 'id'
    )
}}
with cte_table as (
    select *
        , row_number() over(partition by id order by updated_at desc) as rnk
    from {{source('spectrum', 'lnd_btr_disputes')}}
    where 1=1
    {%- if is_incremental() %}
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
    {%- endif %}
)
select id
    , global_id
    , amount_disputed::float as amount_disputed
    , amount_won::float as amount_won
    , case_number
    , chargeback_protection_level
    , created_at::datetime as created_at
    , currency_iso_code
    , graphql_id
    , kind
    , merchant_account_id
    , original_dispute_id
    , processor_comments
    , reason
    , reason_code
    , reason_description
    , received_date::date as received_date
    , reference_number
    , reply_by_date::date as reply_by_date
    , "status"
    , updated_at::datetime as updated_at
    , json_extract_path_text("transaction", 'amount', true)::float as transaction_amount
    , json_extract_path_text("transaction", 'created_at', true)::datetime as transaction_created_at
    , json_extract_path_text("transaction", 'id', true) as transaction_id
    , json_extract_path_text("transaction", 'order_id', true) as transaction_order_id
    , json_extract_path_text("transaction", 'payment_instrument_subtype', true) as transaction_payment_instrument_subtype
    , json_extract_path_text("transaction", 'purchase_order_number', true) as transaction_purchase_order_number
    , getdate() as py_timestamp
from cte_table
where rnk = 1