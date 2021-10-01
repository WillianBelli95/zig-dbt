{{
	config(
		materialized='incremental',
		unique_key='sk_fato_checkins'
	)
}}

select
	md5((e."beginAt" - interval '3 hours')::text + o.id + c.placeid + c.eventid) as sk_fato_checkins
	, (e.beginat - interval '3 hours')::date as sk_date
	, o.id as sk_org
	, c.placeid as sk_place
	, c.eventid as sk_event
	, count(1) as nm_checkins
from {{source('spectrum','trd_checkins')}} c
inner join {{ref('rfd_events')}} e on e.id = c."eventId"
inner join {{source('spectrum','trd_places')}} p on e."placeId" = p.id
inner join {{source('spectrum','trd_organizations')}} o on p."organizationId" = o.id
where o."isTest" = 'false'

{% if is_incremental() %}
	and (e.beginat - interval '3 hours')::date > (select max(sk_date) - interval '7 days' from {{this}})
{% endif %}

group by 1, 2, 3, 4, 5
