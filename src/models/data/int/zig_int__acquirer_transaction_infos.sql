{{
	config(
		materialized="incremental",
		unique_key="acquirertransactionid",
        tags=["concil"]
	)
}}

with cte_table as (
    select id as acquirertransactionid
        , placeid
        , eventid 
        , userid 
        , acquirer 
        , "date" - interval '3 hours' as "date"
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
            when 'safra' then right('000000'||json_extract_path_text(acquirertransaction, 'aut', true), 6) || right('000000000000'||json_extract_path_text(acquirertransaction, 'nsu', true), 12)
            --when 'safraPinpad' then right('000000'||json_extract_path_text(acquirertransaction, 'aut', true), 6) || right('000000000000'||json_extract_path_text(acquirertransaction, 'nsu', true), 12)
            when 'adyen' then coalesce(
                nullif(split_part(split_part(json_extract_path_text(acquirertransaction, 'additionalResponse', true), 'pspReference=', 2), '&', 1), ''),
                nullif(split_part(split_part(json_extract_path_text(acquirertransaction, 'additionalResponse', true), 'transactionReferenceNumber=', 2), '&', 1), ''),
                nullif(json_extract_path_text(acquirertransaction, 'pspReference', true),'')
            ) 
            else null
        end as nsu
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'cardBrand', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'brand', true), '')
            when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, 'credit', 'brand', true), '')
            when 'auttar' then nullif(json_extract_path_text(acquirertransaction, 'brand', true), '')
            --when 'ingresse' then json_extract_path_text(acquirertransaction, '', true)
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'cardType', true), '')
            when 'safra' then nullif(json_extract_path_text(acquirertransaction, 'brand', true), '')
            when 'safraPinpad' then nullif(json_extract_path_text(acquirertransaction, 'cardBrand', true), '')
            when 'adyen' then coalesce(
               nullif(split_part(split_part(json_extract_path_text(acquirertransaction, 'additionalResponse', true), 'applicationLabel=', 2), '&', 1), ''),
                nullif(split_part(split_part(json_extract_path_text(acquirertransaction, 'additionalResponse', true), 'cardScheme=', 2), '&', 1), ''),
                nullif(json_extract_path_text(acquirertransaction, 'paymentMethod', 'brand', true),'')
            ) 
            else null
        end as brand
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'autoCode', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'authorizationCode', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true)
            when 'auttar' then nullif(left(json_extract_path_text(acquirertransaction, 'approvalCode', true), 6), '')
            --when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'processorAuthorizationCode', true), '')
            when 'safra' then nullif(json_extract_path_text(acquirertransaction, 'aut', true), '')
            --when 'safraPinpad' then nullif(json_extract_path_text(acquirertransaction, 'aut', true), '')
            when 'ayden' then coalesce(
                nullif(split_part(split_part(json_extract_path_text(acquirertransaction, 'additionalResponse', true), 'merchantReference=', 2), '&', 1), ''),
                nullif(json_extract_path_text(acquirertransaction, 'merchantReference', true),'')
            )    
            else null
        end as authorization_code
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'bin', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardBin', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true) --nao retorna bin
            when 'auttar' then nullif(left(json_extract_path_text(acquirertransaction, 'cardNumber', true), 6), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'creditCard', 'firstSix', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'bin', true), '')
            when 'safraPinpad' then nullif(left(json_extract_path_text(acquirertransaction, 'maskedPan', true), 6), '')
           -- when 'safra' then nullif(json_extract_path_text(acquirertransaction, 'maskedCard', true), '')
           when 'adyen' then coalesce( 
            nullif(left(json_extract_path_text(acquirertransaction, 'maskedPan', true), 6), ''),
            nullif(json_extract_path_text(acquirertransaction, 'additionalData', 'cardBin', true),'')
           )
            else null
        end as card_bin
        , case acquirer
            when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, 'holder', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardLastDigits', true), '')
            --when 'getnet-online' then json_extract_path_text(acquirertransaction, '', true) --nao retorna card_last_digits
            when 'auttar' then nullif(right(json_extract_path_text(acquirertransaction, 'cardNumber', true), 4), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'creditCard', 'lastFour', true), '')
            when 'braintree' then nullif(json_extract_path_text(acquirertransaction, 'creditCard', 'last4', true), '')
            when 'safra' then nullif(right(json_extract_path_text(acquirertransaction, 'maskedCard', true), 4), '')
            when 'safraPinpad' then nullif(right(json_extract_path_text(acquirertransaction, 'maskedPan', true), 4), '')
            when 'adyen' then nullif(right(json_extract_path_text(acquirertransaction, 'maskedPan', true), 4), '')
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
            when 'safra' then
                nullif(json_extract_path_text(acquirertransaction, 'terminal', true), '')
            --when 'safraPinpad' then
                --nullif(json_extract_path_text(acquirertransaction, 'terminal', true), '')
            else null
            --when 'ayden' then 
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
            when 'safra' then nullif(json_extract_path_text(acquirertransaction, 'authorizedValue', true), '')::float/100
            when 'safraPinpad' then nullif(json_extract_path_text(acquirertransaction, 'amount', true), '')::float/100
            when 'adyen' then coalesce( 
                nullif(json_extract_path_text(acquirertransaction, 'authorizedAmount', true), '')::float,
                nullif(json_extract_path_text(acquirertransaction, 'amount', 'value', true), '')::float
            )
            else null
        end as amount
        , case acquirer
            --when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'getnet' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'auttar' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'ingresse' then nullif(json_extract_path_text(acquirertransaction, 'payment', 'customer', 'document', true), '')
            --when 'braintree' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'safra' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'safraPinpad' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            else null
            --when 'adyen' then nullif(json_extract_path_text(acquirertransaction, 'authorizedAmount', true), '')--::float/100
        end as "document"
        , case acquirer
            --when 'pagseguro' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            when 'getnet' then nullif(json_extract_path_text(acquirertransaction, 'cardholderName', true), '')
            --when 'getnet-online' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'auttar' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'safra' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
            --when 'safraPinpad' then nullif(json_extract_path_text(acquirertransaction, '', true), '')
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
, cte_transacoes as (
	select rfd_credit_authorizations.acquirertransactionid
		, rfd_credit_authorizations.placeId	
		, rfd_credit_authorizations.eventId
		, rfd_credit_authorizations.userId
		, 'app' as tipo
        , null as isclientec
		, coalesce(rfd_credit_authorizations.value, 0)::float / 100 as value
	from {{ ref('rfd_credit_authorizations') }} as rfd_credit_authorizations
	join cte_table on cte_table.acquirertransactionid = rfd_credit_authorizations.acquirertransactionid
	union all 	
	select rfd_card_machine_transactions.acquirer_internalid as acquirertransactionid
		, rfd_card_machine_transactions.placeId	
		, rfd_card_machine_transactions.eventId
		, rfd_card_machine_transactions.userId
		, rfd_card_machine_transactions."method"
        , rfd_card_machine_transactions.isclientec
		, coalesce(rfd_card_machine_transactions.value, 0)::float / 100
	from {{ ref('rfd_card_machine_transactions') }} as rfd_card_machine_transactions
	join cte_table on cte_table.acquirertransactionid = rfd_card_machine_transactions.acquirer_internalid
	union all
	select rfd_app_post_payments.acquirertransactionid
		, rfd_events.placeId	
		, rfd_app_post_payments.eventid 
		, rfd_app_post_payments.userId        
		, 'app'
        , null as isclientec
		, coalesce(rfd_app_post_payments.value,0)::float / 100 as value
	from {{ ref('rfd_app_post_payments') }} as rfd_app_post_payments
    join cte_table on cte_table.acquirertransactionid = rfd_app_post_payments.acquirertransactionid
	join {{ ref('rfd_events') }} as rfd_events
		on rfd_app_post_payments.eventid = rfd_events.id
)
select cte_table.acquirertransactionid
    , cte_table.placeid
    , cte_table.eventid 
    , cte_table.userid 
    , cte_table.acquirer 
    , cte_table."date"
    , cte_table.hassucceded
    , {{ normalize_null_values('cte_table.nsu', '') }} as nsu
    , {{ normalize_null_values('cte_table.authorization_code') }} as authorization_code
    , {{ normalize_null_values('cte_table.brand', '') }} as brand
    , {{ normalize_null_values('cte_table.card_bin', '') }} as card_bin
    , {{ normalize_null_values('cte_table.card_last_digits', '') }} as card_last_digits
    , {{ normalize_null_values('cte_table.terminal_serial_number', '') }} as terminal_serial_number
    , {{ normalize_null_values('cte_table.document', '') }} as document
    , {{ normalize_null_values('cte_table.card_holder_name', '') }} as card_holder_name
    , coalesce(cte_transacoes.value, cte_table.amount) as amount
    , case when cte_table.nsu = '000000000000000' then true else false end as is_error
    , coalesce(cte_transacoes.tipo, 'SEM INFO') as tipo
    , cte_transacoes.isclientec
    , cte_table.dms_timestamp
from cte_table
left join cte_transacoes on cte_table.acquirertransactionid = cte_transacoes.acquirertransactionid