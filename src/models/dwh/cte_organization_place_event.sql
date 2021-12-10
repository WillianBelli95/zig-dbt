{{
    config(
        materialized='ephemeral'
    )
}}

select rfd_events.id as eventid
    , rfd_places.id as placeid
    , organizationid
    , rfd_place_configs.ishouse
    , (rfd_events.beginat - interval '3 hours')::date as beginat
from {{ref('rfd_places')}}
join {{ref('rfd_place_configs')}} on rfd_places.id = rfd_place_configs.placeid
join {{ref('rfd_events')}} on rfd_places.id = rfd_events.placeid
where not rfd_places.isdeleted