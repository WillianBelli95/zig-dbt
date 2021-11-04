{{
    config(
        materialized='view'
    )
}}

with cte_places as (
	select *
	from {{ref('cte_organization_place_event')}}
)
select rfd_checkins.id
	, rfd_checkins.userid
	, cte_places.organizationid
	, cte_places.placeid
	, cte_places.eventid
    , cte_places.beginat
	, rfd_checkins.firstinteraction - interval '3 hours' as checkin
	, cte_places.ishouse
from rfd.rfd_checkins
join cte_places using(eventid)