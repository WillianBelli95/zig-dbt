

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_device_event_activities"

    
    where 1=1
        and partition_0::int = date_part(year, getdate())
		and partition_1::int = date_part(month, getdate())
        
            and partition_2::int = date_part(day, getdate())
        
    

)
select id
	, case isdeleted when 'true' then true else false end as isdeleted
	, createdat
	, createdby
	, deviceid
	, eventid
	, lastactivity
	, case hasfinishedactivity when 'true' then true else false end as hasfinishedactivity
	, employeeid
	, dms_timestamp
    , coalesce(op, 'I') as op
from cte_table
where rnk = 1