

  create  table
    "lakehouse_prd"."rfd"."rfd_events__dbt_tmp"
    
    
  as (
    select "id"
	,"createdat"
	,"updatedat"
	,"createdby"
	,case "isdeleted" when 'true' then true else false end as "isdeleted"
	,"name"
	,"placeid"
	--,"imageid"
	,"status"
	,"beginat"
	,"endat"
	,"transactionscount"
	,"financialclosing" as "financialclosingid"
	--,"config"
	,"offlinekey"
	,"description"
	--,"cover"
	--,"location"
	,case "isclosing" when 'true' then true else false end as "isclosing"
from "lakehouse_prd"."spectrum"."trd_events"
  );