
      

  create  table
    "lakehouse_prd"."rfd"."rfd_device_event_activities__dbt_tmp"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_device_event_activities"

    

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
    , op
from cte_table
where rnk = 1
  );
  