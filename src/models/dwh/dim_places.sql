{{
    config(
        enabled=false,
        materialized='table'
    )
}}

select places.id as placeid
    , organizationid
    , places."name"
    , place_configs.ishouse
    , row_number() over(order by places.id asc) as sk_pbi_places
from {{ref('rfd_places')}} as places
join {{ref('rfd_place_configs')}} as place_configs on places.id = place_configs.placeid
where not places.isdeleted
