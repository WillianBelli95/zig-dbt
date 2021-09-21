select
    p."id"                  as "placeId"
    ,p."name"               as "placeName"
    ,p."organizationId"     as "orgId"
    ,o."name"               as "orgName"
    ,pc."isHouse"
from {{source('spectrum','trd_places')}} p
inner join {{source('spectrum','trd_organizations')}} o on p."organizationId" = o."id"
inner join {{source('spectrum','trd_place_configs')}} pc on p."id"=pc."placeId"
where p."isDeleted"='false'
 and  o."isTest"='false'
