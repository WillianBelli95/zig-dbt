

  create  table
    "lakehouse_prd"."rfd"."rfd_device_event_activities__dbt_tmp"
    
    
  as (
    select id
	, case isdeleted when 'true' then true else false end as isdeleted
	, createdat
	, createdby
	, deviceid
	, eventid
	, lastactivity
	, case hasfinishedactivity when 'true' then true else false end as hasfinishedactivity
	, employeeid
from "lakehouse_prd"."spectrum"."trd_device_event_activities"
  );