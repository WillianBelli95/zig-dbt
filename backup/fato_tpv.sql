{{
	config(
		materialized='incremental',
        unique_key='sk_fato_tpv'
	)
}}

select
   md5((e."beginAt" - interval '3 hours')::text + e.id + o.id + p.id) as sk_fato_tpv
   , (e."beginAt" - interval '3 hours')::date as sk_date
   , e.id as sk_event
   , o.id as sk_org
   , p.id as sk_place
   , pc.isHouse as fl_ishouse
   , sum("barIncome" + "entranceIncome" + "barMinimumConsumption")/100::decimal as nm_tpv
from {{ref('rfd_financial_closings')}} fc
inner join {{ref('rfd_places')}} p on fc."placeid" = p.id
inner join {{ref('rfd_organizations')}} o on p."organizationid" = o.id
inner join {{ref('rfd_events')}} e on fc."eventid" = e.id
inner join {{ref('rfd_place_configs')}} pc on p.id=pc."placeid"
where 1=1
    and not o."istest"
    and not o."isdeleted"
    and not p."isdeleted"

{% if is_incremental() %}
    and (e."beginAt" - interval '3 hours')::date >= (select max(sk_date) - interval '7 days' from {{this}})
{% endif %}

group by 1,2,3,4,5,6
