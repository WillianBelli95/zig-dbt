{{
  config(
    tags=["daily"]
  )
}}
select	
	   nsu
	 , acquirer
	 , coalesce(system_origin , (select system_origin from data.data_int__acquirer_conciliation as tmp
where tmp.integration_terminal = original_table.integration_terminal 
and tmp.integration_date::date = original_table.integration_date::date
and tmp.system_origin is not null limit 1))
as system_origin  
	, acquirer_transaction_id
	, coalesce(place_id,(select place_id from data.data_int__acquirer_conciliation as tmp
where tmp.integration_terminal = original_table.integration_terminal
and	tmp.integration_date::date = original_table.integration_date::date
and tmp.place_id is not null limit 1))
as place_id 
	, coalesce(event_id ,(select event_id  from data.data_int__acquirer_conciliation as tmp
where tmp.integration_terminal = original_table.integration_terminal
and	tmp.integration_date::date = original_table.integration_date::date
and tmp.event_id  is not null limit 1))
as event_id 
		,  beginat 
		,  is_transaction_found
		,  	coalesce(transaction_terminal ,(select transaction_terminal from data.data_int__acquirer_conciliation as tmp
where tmp.integration_terminal = original_table.integration_terminal
and	tmp.integration_date::date = original_table.integration_date::date
and tmp.transaction_terminal is not null limit 1))
as transaction_terminal
		,  transaction_value
		,  transaction_date
		,  transaction_type
		,  chave_concil
		,  is_integration_found
		,  integration_terminal
		,  integration_value
		,  integration_date
		,  integration_type
		,  is_same_amount
		,  is_found_both
from {{ref('data_int__acquirer_conciliation')}} as original_table
where 1 = 1
	
