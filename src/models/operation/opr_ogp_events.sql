with events as (
select
		place_id,
		avg(device_quantity) as device_quantity,
		avg(tpv) as tpv
from
		{{ref('opr_kpi_events')}}
group by
		place_id
)
select 
		opr_int__ogp_events.*,
		round(coalesce(events.device_quantity, 0),2) as device_quantity,
		round(coalesce(events.tpv, 0),2) as tpv
from 
		{{ref('opr_int__ogp_events')}}
left join
		events
on
		events.place_id = opr_int__ogp_events.place_id
order by
		event_slug