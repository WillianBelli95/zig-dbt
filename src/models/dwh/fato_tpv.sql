{{
	config(
		materialized='incremental',
        unique_key='sk_fato_tpv'
	)
}}

select
   md5((e."beginAt" - interval '3 hours')::text + e.id + o.id + p.id) as sk_fato_tpv
   ,(e."beginAt" - interval '3 hours')::date as sk_date
   ,e.id as sk_event
   ,o.id as sk_org
   ,p.id as sk_place
   ,case pc.isHouse when 'true' then true else false end as fl_ishouse
   ,sum("barIncome" + "entranceIncome" + "barMinimumConsumption")/100::decimal as nm_tpv
from {{ref('rfd_financial_closings')}} fc
inner join {{source('spectrum','trd_places')}} p on fc."placeid" = p.id
inner join {{source('spectrum','trd_organizations')}} o on p."organizationid" = o.id
inner join {{source('spectrum','trd_events')}} e on fc."eventid" = e.id
inner join {{source('spectrum','trd_place_configs')}} pc on p.id=pc."placeid"
where 1=1
    and o."istest" = 'false'
    and o."isdeleted" = 'false'
    and p."isdeleted" = 'false'

{% if is_incremental() %}
    and (e."beginAt" - interval '3 hours')::date >= (select max(sk_date) - interval '7 days' from {{this}})
{% endif %}

group by 1,2,3,4,5,6
