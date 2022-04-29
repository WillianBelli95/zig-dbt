{{
    config(
        enabled=true,
        materialized='table'
    )
}}

select places.id as placeid
    , organizations.organizationid
    , organizations.sk_pbi_organizations
    , places."name"
    , place_configs.ishouse
    , row_number() over(order by sk_pbi_organizations asc, places.id asc) as sk_pbi_places
from {{ref('rfd_places')}} as places
join {{ref('rfd_place_configs')}} as place_configs on places.id = place_configs.placeid
join {{ref('dim_organizations')}} as organizations on places.organizationid = organizations.organizationid
where not places.isdeleted
