select distinct
	  upper(rfd_places."name") as name
	, placelogo
	, (rfd_recharge_rescue_operations.createdat::date - interval '3 hours')::date as data
	, 'http://www.reembolsoaqui.com.br/' || rfd_recharge_rescue_operations.slug as site 
---	, rfd_recharge_rescue_operations.isdeleted
	, rfd_recharge_rescue_operations.rechargesince::date - interval '3 hours' as rechargesince
	, rfd_recharge_rescue_operations.rechargeuntil::date - interval '3 hours' as rechargeuntil
	, rfd_recharge_rescue_operations.requestsince::date  - interval '3 hours' as requestsince
	,rfd_recharge_rescue_operations.requestuntil::Date - interval '3 hours' as requestuntil
	,termsofservice as termsofservice
	, case when requestuntil > current_date then 'ABERTO'
	        else 'ENCERRADO' end "STATUS"
from
	{{ref('rfd_recharge_rescue_operations')}}
inner join
	{{ref('rfd_places')}} on rfd_recharge_rescue_operations.placeid = rfd_places.id
where 1=1

order by requestuntil desc