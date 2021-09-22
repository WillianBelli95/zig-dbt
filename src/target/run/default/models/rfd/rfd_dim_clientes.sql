

  create  table
    "lakehouse_prd"."rfd"."rfd_dim_clientes__dbt_tmp"
    
    
  as (
    select
    p."id"                  as "placeId"
    ,p."name"               as "placeName"
    ,p."organizationId"     as "orgId"
    ,o."name"               as "orgName"
    ,pc."isHouse"
from "lakehouse_prd"."spectrum"."trd_places" p
inner join "lakehouse_prd"."spectrum"."trd_organizations" o on p."organizationId" = o."id"
inner join "lakehouse_prd"."spectrum"."trd_place_configs" pc on p."id"=pc."placeId"
where p."isDeleted"='false'
 and  o."isTest"='false'
  );