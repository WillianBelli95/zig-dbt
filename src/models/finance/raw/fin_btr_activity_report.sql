{{
	config(
        enabled=true,
        tags=["concil"]
	)
}}

select merchant_account_id
    , record_type
    , record_subtype
    , record_id
    , "status"
    , presentment_currency
    , presentment_amount
    , tax_amount
    , settlement_currency
    , settlement_amount
    , {{normalize_null_values('effective_date', 'date')}} as effective_date
    , order_id
    , purchase_order_number
    , payment_instrument_type
    , payment_instrument_subtype
    , card_type
    , customer_id
    , installment_disbursed
    , {{normalize_null_values('projected_disbursement_date', 'date')}} as projected_disbursement_date
    , number_of_installments
    , installment_number
    , reason
    , adjuster_id
    , total_fee_amount
    , original_record_id
    , getdate() as py_timestamp
from {{source('spectrum','lnd_btr_activity_report')}}
/*where 1=1
    {{ incremental_partition_where() }}*/