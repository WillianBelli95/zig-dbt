{{
	config(
		tags=["daily"]
	)
}}

select
    userid
    , placeid
	, eventid
	, firstinteraction - interval '3 hours' as checkin_time
	, firstinteraction::date - lag(firstinteraction, 1) over(partition by userid order by firstinteraction asc)::date as delta_checkins
from {{ref('rfd_checkins')}}