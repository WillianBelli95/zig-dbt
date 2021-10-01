
      

  create  table
    "lakehouse_prd"."rfd"."rfd_events__dbt_tmp"
    
    
  as (
    

with cte_table as (
    select *
        , row_number() over(partition by id order by dms_timestamp desc) as rnk
    from "lakehouse_prd"."spectrum"."lnd_zig_events"

    

)
select "id"
	, "createdat"
	, "updatedat"
	, "createdby"
	, case "isdeleted" when 'true' then true else false end as "isdeleted"
	, "name"
	, "placeid"
	--, "imageid"
	, "status"
	, "beginat"
	, "endat"
	, "transactionscount"
	, "financialclosing" as "financialclosingid"
	--, "config"
	, "offlinekey"
	, "description"
	--, "cover"
	--, "location"
	, case "isclosing" when 'true' then true else false end as "isclosing"
    , dms_timestamp
    , op
from cte_table
where rnk = 1
  );
  