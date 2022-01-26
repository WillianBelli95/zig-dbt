{{
    config(
        enabled=true,
        materialized='ephemeral'
    )
}}

select events.id as eventid
    , placeid
    , (events.beginat - interval '3 hours')::date as beginat
    , row_number() over(order by events.id asc) as sk_pbi_events
from {{ref('rfd_events')}} as events
where not events.isdeleted