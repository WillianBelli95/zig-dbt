select
    p."id"                  as "placeId"
    ,p."name"               as "placeName"
    ,p."organizationId"     as "orgId"
    ,o."name"               as "orgName"
    ,pc."isHouse"
from {{ref('rfd_places')}} p
inner join {{ref('rfd_organizations')}} o on p."organizationId" = o."id"
inner join {{ref('rfd_place_configs')}} pc on p."id"=pc."placeId"
where not p."isDeleted"
 and not o."isTest"
