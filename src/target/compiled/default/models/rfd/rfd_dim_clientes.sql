select
    p."id" "placeId"
    ,p."name" "placeName"
    ,p."organizationId" "orgId"
    ,o."name" "orgName"
    ,pc."isHouse"
from spectrum.trd_places p
inner join spectrum.trd_organizations o on p."organizationId" = o."id"
inner join spectrum.trd_place_configs pc on p."id"=pc."placeId"
where p."isDeleted"='false'
and  o."isTest"='false'