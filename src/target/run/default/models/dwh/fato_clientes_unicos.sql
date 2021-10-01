
      

  create  table
    "lakehouse_prd"."dwh"."fato_clientes_unicos__dbt_tmp"
    
    
  as (
    

select md5((e."beginAt" - interval '3 hours')::text) as sk_fato_clientes_unicos
	, (e.beginat - interval '3 hours')::date as sk_date
	, count(distinct u.id) as nm_clientes_unicos
from "lakehouse_prd"."spectrum"."trd_checkins" c
inner join "lakehouse_prd"."rfd"."rfd_users" u ON u.id = "userId"
inner join "lakehouse_prd"."rfd"."rfd_events" e on e.id = c."eventId"
inner join "lakehouse_prd"."spectrum"."trd_places" p on e."placeId" = p.id
inner join "lakehouse_prd"."spectrum"."trd_organizations" o on p."organizationId" = o.id
where o."istest" = 'false'
    --and not u."isforeign"



group by 1, 2
  );
  