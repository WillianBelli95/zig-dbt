{{
	config(
        enabled=true
	)
}}

select merchant_account_id
    , transaction_id
    , original_sale_transaction_id
    , transaction_type
    , presentment_currency
    , original_sale_amount
    , settlement_currency
    , settlement_amount
    , settlement_date::date as settlement_date
    , disbursement_date::date as disbursement_date
    , payment_instrument
    , card_brand
    , card_type
    , first_6_of_cc
    , issuing_bank
    , refunded_amount
    , refund_type
    , exchange_rate
    , order_id
    , acquirer_reference_number
    , card_issuing_country
    , "discount"
    , discount_credit
    , funds_anticipation_fee
    , funds_anticipation_fee_credit
    , per_transaction_fee
    , per_transaction_fee_credit
    , braintree_total_amount
    , multicurrency_fee_amount
    , multicurrency_fee_credit
    , total_fee_amount
    , number_of_installments
    , installment_number
    , "reason"
    , adjuster_id
    , record_type
    , record_subtype
from {{source('spectrum','lnd_btr_transaction_level_fee_report')}}
/*where 1=1
    {{ incremental_partition_where() }}*/