{{
	config(
		materialized='incremental',
		unique_key='sk_fato_usuarios_unicos'
	)
}}

select md5((e."beginAt" - interval '3 hours')::text) as sk_fato_usuarios_unicos
	, (e.beginat - interval '3 hours')::date as sk_date
	, count(distinct u.id) as nm_clientes_unicos
from {{source('spectrum','trd_checkins')}} c
inner join {{ref('rfd_users')}} u ON u.id = "userId"
inner join {{ref('rfd_events')}} e on e.id = c."eventId"
inner join {{source('spectrum','trd_places')}} p on e."placeId" = p.id
inner join {{source('spectrum','trd_organizations')}} o on p."organizationId" = o.id
where o."istest" = 'false'
    --and not u."isforeign"

{% if is_incremental() %}
    and (e."beginAt" - interval '3 hours')::date > (select max(sk_date) from {{this}})
{% endif %}

group by 1, 2
