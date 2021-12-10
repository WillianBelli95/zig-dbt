{{
    config(
        materialized='view'
    )
}}

with cte_places as (
	select *
	from {{ref('cte_organization_place_event')}}
)
, cte_checkins as (
    select rfd_checkins.id
        , rfd_checkins.userid
        , cte_places.organizationid
        , cte_places.placeid
        , cte_places.eventid
        , cte_places.beginat
        , rfd_checkins.firstinteraction - interval '3 hours' as checkinat
        , cte_places.ishouse
        , row_number() over(partition by rfd_checkins.userid, cte_places.placeid order by firstinteraction asc) as rnk
    from {{ref('rfd_checkins')}}
    join cte_places using(eventid)
)
select id, userid, organizationid, placeid, eventid, beginat, checkinat, ishouse
    , case rnk when 1 then true else false end as isfirstcheckin
from cte_checkins