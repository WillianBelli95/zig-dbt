
select 
		distinct
	     upper(rfd_places."name") as estabelecimento
		,rfd_places.id as placeid
		, upper(rfd_events.name) as evento
    	, placelogo
    	, max(rfd_events.beginat::date - interval '3 hours')::date as data
    	, 'http://www.reembolsoaqui.com.br/' || rfd_recharge_rescue_operations.slug as site 
	    , rfd_recharge_rescue_operations.isdeleted as isdeleted
    	, rfd_recharge_rescue_operations.rechargesince::date - interval '3 hours' as rechargesince
    	, rfd_recharge_rescue_operations.rechargeuntil::date - interval '3 hours' as rechargeuntil
    	, rfd_recharge_rescue_operations.requestsince::date  - interval '3 hours' as requestsince
    	,rfd_recharge_rescue_operations.requestuntil::Date - interval '3 hours' as requestuntil
    	,termsofservice as termsofservice
    	, case
    	    when 
    	        requestuntil > current_date
    	    then
    	        'ABERTO'
	        else
	            'ENCERRADO'
	        end 
	            "STATUS"
from 				
	{{ref('rfd_recharge_rescue_operations')}}
join
		{{ref('rfd_places')}} 
on 
		rfd_recharge_rescue_operations.placeid = rfd_places.id
join
		{{ref('rfd_events')}}
on
		rfd_events.placeid = rfd_places.id 	

where 1 = 1
and 
	rfd_recharge_rescue_operations.isdeleted = 'false'

group by 
		rfd_places.name,
		rfd_places.id,  
		rfd_events.name,
        placelogo,
        slug,
        rechargesince,
        rechargeuntil,
        requestsince,
        requestuntil,
        termsofservice,
		rfd_recharge_rescue_operations.isdeleted

order by requestuntil desc