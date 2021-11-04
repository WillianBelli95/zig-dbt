

  create view "lakehouse_prd"."dwh"."fct_checkins__dbt_tmp" as (
    

with  __dbt__cte__cte_organization_place_event as (


select rfd_events.id as eventid
    , rfd_places.id as placeid
    , organizationid
    , rfd_place_configs.ishouse
    , (rfd_events.beginat - interval '3 hours')::date as beginat
from rfd.rfd_places
join rfd.rfd_place_configs on rfd_places.id = rfd_place_configs.placeid
join rfd.rfd_events on rfd_places.id = rfd_events.placeid
where not rfd_places.isdeleted
),cte_places as (
	select *
	from __dbt__cte__cte_organization_place_event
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
  ) ;
