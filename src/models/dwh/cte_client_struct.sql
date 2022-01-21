{{
    config(
        materialized='ephemeral'
    )
}}

select organizations.sk_pbi_organizations
    , organizations."name" as organization_name
    , organizations.organizationid
    , places.sk_pbi_places
    , places."name" as place_name
    , places.placeid
    , places.ishouse
    , events.sk_pbi_events
    , events.beginat
    , events.eventid
from {{ref('dim_organizations')}} as organizations
join {{ref('dim_places')}} as places on organizations.organizationid = places.organizationid
join {{ref('dim_events')}} as events on places.placeid = events.placeid
