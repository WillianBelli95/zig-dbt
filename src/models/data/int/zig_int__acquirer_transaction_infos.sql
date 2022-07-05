{{
	config(
		materialized="incremental",
		unique_key="acquirertransactionid"
	)
}}

with cte_table as (
    select id as acquirertransactionid
        , placeid
        , eventid 
        , userid 
        , acquirer 
        , "date"
        , hassucceded
        , case acquirer
            when 'pagseguro' then coalesce(
                nullif(json_extract_path_text(acquirertransaction, 'transactionCode', true), ''),
                nullif(json_extract_path_text(acquirertransaction, 'originalTransaction', 'transactionCode', true), '')
            )
            when 'getnet' then right('000000'||json_extract_path_text(acquirertransaction, 'authorizationCode', true), 6) || right('000000000'||json_extract_path_text(acquirertransaction, 'nsu', true), 9)
            when 'getnet-online' then right('000000'||json_extract_path_text(acquirertransaction, 'credit', 'terminal_nsu', true), 6) || right('000000000'||json_extract_path_text(acquirertransaction, 'credit', 'acquirer_transaction_id', true), 9)
            when 'auttar' then right('000000'||json_extract_path_text(acquirertransaction, 'approvalCode', true), 6) || right('000000000'||json_extract_path_text(acquirertransaction, 'authorizerNsu', true), 9)
            when 'ingresse' then json_extract_path_text(acquirertransaction, 'payment', 'details', 'nsu', true)
            when 'braintree' then json_extract_path_text(acquirertransaction, 'id', true)
            else null
        end as nsu
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'cardBrand', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'brand', true), '')
            when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, 'credit', 'brand', true), '')
            when 'auttar' then nullif(json_extract_path_text(acquirertransaction, 'brand', true), '')
            --when 'ingresse' then json_extract_path_text(acquirertransaction, '', true)
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'cardType', true), '')
            else null
        end as brand
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'autoCode', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'authorizationCode', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true)
            when 'auttar' then nullif(left(json_extract_path_text(acquirertransaction, 'approvalCode', true), 6), '')
            --when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'processorAuthorizationCode', true), '')
            else null
        end as authorization_code
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'bin', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardBin', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true) --nao retorna bin
            when 'auttar' then nullif(left(json_extract_path_text(acquirertransaction, 'cardNumber', true), 6), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'creditCard', 'firstSix', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'bin', true), '')
            else null
        end as card_bin
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'holder', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardLastDigits', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true) --nao retorna card_last_digits
            when 'auttar' then nullif(right(json_extract_path_text(acquirertransaction, 'cardNumber', true), 4), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'creditCard', 'lastFour', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'last4', true), '')
            else null
        end as card_last_digits
        , case acquirer
            when 'pagseguro' then coalesce(
                nullif(json_extract_path_text(acquirertransaction, 'terminalSerialNumber', true), ''),
                nullif(json_extract_path_text(acquirertransaction, 'originalTransaction', 'terminalSerialNumber', true), '')
            )
            when 'getnet' then coalesce(
                nullif(json_extract_path_text(acquirertransaction, 'logicNumber', true), ''),
                nullif(json_extract_path_text(acquirertransaction, 'originalTransaction', 'logicNumber', true), '')
            )
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true) --nao retorna terminal_serial_number
            when 'auttar' then nullif(json_extract_path_text(acquirertransaction, 'terminal', true), '')
            --when 'ingresse' then json_extract_path_text(acquirertransaction, '', true)
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'last4', true), '')
            else null
        end as terminal_serial_number
        , case acquirer
            when 'pagseguro' then coalesce(
                nullif(json_extract_path_text(acquirertransaction, 'originalAmount', true), ''),
                nullif(json_extract_path_text(acquirertransaction, 'originalTransaction', 'originalAmount', true), '')
            )::float/100
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')::float/100
            when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')::float/100
            when 'auttar' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')::float
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'sum_up', true), '')::float
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')::float
            else null
        end as amount
        , case acquirer
            --when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'getnet' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'auttar' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'customer', 'document', true), '')
            --when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')
            else null
        end as "document"
        , case acquirer
            --when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardholderName', true), '')
            --when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'auttar' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'customer', 'name', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'customer', 'firstName', true), '') || nullif(json_extract_path_text(acquirertransaction, 'customer', 'lastName', true), '')
            else null
        end as card_holder_name
        , dms_timestamp::datetime as dms_timestamp
    from {{ ref('rfd_acquirer_transactions') }}
    where 1=1
    {% if is_incremental() %}
        and dms_timestamp::datetime > (select max(dms_timestamp) from {{ this }}) 
    {% endif %}
)
select acquirertransactionid
    , placeid
    , eventid 
    , userid 
    , acquirer 
    , "date"
    , hassucceded
    , {{ normalize_null_values('nsu', '') }} as nsu
    , {{ normalize_null_values('brand', '') }} as brand
    , {{ normalize_null_values('card_bin', '') }} as card_bin
    , {{ normalize_null_values('card_last_digits', '') }} as card_last_digits
    , {{ normalize_null_values('terminal_serial_number', '') }} as terminal_serial_number
    , {{ normalize_null_values('document', '') }} as document
    , {{ normalize_null_values('card_holder_name', '') }} as card_holder_name
    , amount
    , case when nsu = '000000000000000' then true else false end as is_error
    , dms_timestamp
from cte_table